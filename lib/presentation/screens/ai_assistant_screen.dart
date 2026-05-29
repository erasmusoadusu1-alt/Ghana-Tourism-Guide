import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; 
import 'package:provider/provider.dart'; 
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:share_plus/share_plus.dart'; // <-- Required for native sharing
import '../../services/ai_service.dart';
import '../../theme/app_colors.dart';
import '../providers/place_provider.dart'; 

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _historySearchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIService _aiService = AIService();

  StreamSubscription<String>? _aiSubscription;

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  String _historySearchQuery = "";
  
  String _currentChatId = DateTime.now().millisecondsSinceEpoch.toString();

  final List<Map<String, dynamic>> _suggestions = [
    {'icon': '🏛️', 'text': 'Recommend a historical site'},
    {'icon': '🏖️', 'text': 'Best beaches in Ghana'},
    {'icon': '📅', 'text': 'Plan a 2-day trip to Accra'},
    {'icon': '🍲', 'text': 'Where can I find the best Jollof?'},
  ];

  @override
  void dispose() {
    _aiSubscription?.cancel(); 
    _controller.dispose();
    _historySearchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _editPrompt(String oldText) {
    _controller.text = oldText;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: _controller.text.length),
    );
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Copied to clipboard!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // --- NATIVE SHARING FUNCTION ---
  void _shareMessage(String text) {
    // This triggers the phone's native share menu (WhatsApp, Email, etc.)
    SharePlus.instance.share(
      ShareParams(
      text: text, 
      subject: 'Travel Recommendation from Chat GTG'
      ),
    );
  }

  void _submitFeedback(bool isPositive) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isPositive ? 'Thanks for the positive feedback! 👍' : 'Thanks, we will use this to improve. 💡'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryGreen,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _regenerateResponse(int aiIndex) {
    if (aiIndex > 0) {
      String lastPrompt = _messages[aiIndex - 1]["text"];
      _sendMessage(text: lastPrompt);
    }
  }

  void _sendMessage({String? text}) async {
    String userText = text ?? _controller.text.trim();
    if (userText.isEmpty || _isLoading) return;

    final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;

    if (_messages.isEmpty && isLoggedIn) {
      FirebaseFirestore.instance.collection('chats').doc(_currentChatId).set({
        'title': userText, 
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    setState(() {
      _messages.add({"role": "user", "text": userText, "time": DateTime.now()});
      _messages.add({"role": "ai", "text": "", "time": DateTime.now()}); 
      _isLoading = true;
      _controller.clear();
    });
    
    _scrollToBottom();

    final placeProvider = Provider.of<PlaceProvider>(context, listen: false);
    
    if (placeProvider.allPlaces.isEmpty) {
      await placeProvider.loadPlaces();
    }
    
    final placeNames = placeProvider.allPlaces.map((p) => p.name).toList();

    _aiSubscription = _aiService.getTravelAdviceStream(userText, _currentChatId, placeNames).listen(
      (chunk) {
        if (mounted) {
          setState(() => _messages.last["text"] += chunk);
          _scrollToBottom();
        }
      },
      onDone: () => setState(() => _isLoading = false),
      onError: (e) => setState(() => _isLoading = false),
    );
  }

  void _stopRequest() {
    _aiSubscription?.cancel();
    setState(() => _isLoading = false);
  }

  void _createNewChat({bool fromDrawer = false}) {
    _stopRequest(); 
    setState(() {
      _messages = [];
      _currentChatId = DateTime.now().millisecondsSinceEpoch.toString();
    });
    
    if (fromDrawer) {
      Navigator.pop(context); 
    }
  }

  void _loadOldChat(String chatId) async {
    _stopRequest(); 
    setState(() {
      _isLoading = true;
      _messages = [];
      _currentChatId = chatId;
    });
    Navigator.pop(context);

    final snapshot = await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp') 
        .get();

    final loadedMessages = snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        "role": data['sender'] == 'ai' ? 'ai' : 'user',
        "text": data['text'] ?? '',
        "time": (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      };
    }).toList();

    setState(() {
      _messages = loadedMessages;
      _isLoading = false;
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: _buildHistoryDrawer(isDark),
      appBar: AppBar(
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Chat GTG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('Powered by Gemini', style: TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: () => _createNewChat(fromDrawer: false), 
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty 
              ? _buildWelcomeState(isDark) 
              : _buildChatList(isDark),
          ),
          if (_isLoading) _buildTypingIndicator(isDark),
          _buildInputArea(isDark),
        ],
      ),
    );
  }

  Widget _buildHistoryDrawer(bool isDark) {
    final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: isDark ? Colors.black : AppColors.primaryGreen),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white, size: 40),
                  SizedBox(height: 10),
                  Text('Chat History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.home_rounded, color: AppColors.primaryGreen),
            title: const Text('Back to Home', style: TextStyle(fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context); 
              Navigator.pop(context); 
            },
          ),
          const Divider(),
          
          if (isLoggedIn) ...[
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _historySearchController,
                onChanged: (val) => setState(() => _historySearchQuery = val),
                decoration: InputDecoration(
                  hintText: 'Search chats...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: isDark ? Colors.grey[900] : Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add, color: Colors.blue),
              title: const Text('New Chat', style: TextStyle(fontWeight: FontWeight.bold)),
              onTap: () => _createNewChat(fromDrawer: true),
            ),
            const Divider(),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('chats').orderBy('timestamp', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No recent chats', style: TextStyle(color: Colors.grey)));
                  }
                  final docs = snapshot.data!.docs.where((doc) {
                    final title = (doc.data() as Map<String, dynamic>)['title']?.toString().toLowerCase() ?? '';
                    return title.contains(_historySearchQuery.toLowerCase());
                  }).toList();
                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final title = (doc.data() as Map<String, dynamic>)['title'] ?? 'New Chat';
                      return ListTile(
                        leading: const Icon(Icons.chat_bubble_outline, size: 18),
                        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                          onPressed: () => FirebaseFirestore.instance.collection('chats').doc(doc.id).delete(),
                        ),
                        onTap: () => _loadOldChat(doc.id), 
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_sweep, color: Colors.red),
              title: const Text('Clear All', style: TextStyle(color: Colors.red)),
              onTap: () async {
                final snapshot = await FirebaseFirestore.instance.collection('chats').get();
                for (var doc in snapshot.docs) {
                  await doc.reference.delete();
                }
                if (!mounted) return;
                Navigator.pop(context);
              },
            ),
          ] else ...[
             Expanded(
               child: Center(
                 child: Padding(
                   padding: const EdgeInsets.all(24.0),
                   child: Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       Icon(Icons.lock_outline, size: 48, color: Colors.grey[400]),
                       const SizedBox(height: 16),
                       Text(
                         'Sign in to save and view your chat history.',
                         textAlign: TextAlign.center,
                         style: TextStyle(color: Colors.grey[600], fontSize: 16),
                       ),
                     ],
                   ),
                 ),
               ),
             ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildWelcomeState(bool isDark) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.15),
                child: Icon(Icons.auto_awesome, size: 45, color: AppColors.primaryGreen),
              ),
              const SizedBox(height: 24),
              Text('Your AI Travel Advisor', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(height: 12),
              Text('I can help you plan trips, find local food,\nand discover hidden gems in Ghana.', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey[600], height: 1.4)),
              const SizedBox(height: 40),
              const Text('Try asking:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: _suggestions.map((s) => _buildSuggestionChip(s, isDark)).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(Map<String, dynamic> s, bool isDark) {
    return ActionChip(
      avatar: Text(s['icon']),
      label: Text(s['text']),
      backgroundColor: isDark ? Colors.grey[900] : Colors.white,
      side: BorderSide(color: AppColors.primaryGreen.withValues(alpha: 0.3)),
      shape: const StadiumBorder(),
      onPressed: () => _sendMessage(text: s['text']),
    );
  }

  Widget _buildChatList(bool isDark) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        final isUser = msg["role"] == "user";
        final timeString = DateFormat('jm').format(msg["time"]);

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isUser ? AppColors.primaryGreen : (isDark ? Colors.grey[850] : Colors.grey[200]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(msg["text"]!, style: TextStyle(color: isUser || isDark ? Colors.white : Colors.black87, fontSize: 15, height: 1.4)),
              ),
              
              if (!isUser && msg["text"].isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(left: 8, top: 4),
                  child: Text("Chat GTG is AI and can make mistakes.", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey)),
                ),
              
              const SizedBox(height: 6),
              
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  if (!isUser) ...[
                    _buildIconBtn(Icons.thumb_up_alt_outlined, () => _submitFeedback(true)),
                    _buildIconBtn(Icons.thumb_down_alt_outlined, () => _submitFeedback(false)),
                    _buildIconBtn(Icons.refresh_rounded, () => _regenerateResponse(index)),
                    
                    // --- THE SHARE BUTTON ---
                    _buildIconBtn(Icons.ios_share_rounded, () => _shareMessage(msg["text"]!)),
                    
                    _buildIconBtn(Icons.copy_rounded, () => _copyToClipboard(msg["text"]!)),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_horiz_rounded, size: 18, color: Colors.grey[500]),
                      padding: EdgeInsets.zero,
                      tooltip: 'More options',
                      color: isDark ? Colors.grey[850] : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      onSelected: (value) {
                        if (value == 'listen') {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Audio feature coming soon! 🔊'), backgroundColor: AppColors.primaryGreen));
                        } else if (value == 'save') {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to your itinerary! 📅'), backgroundColor: AppColors.primaryGreen));
                        } else if (value == 'report') {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Issue reported to admin. 🚩'), backgroundColor: AppColors.primaryGreen));
                        }
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'listen',
                          child: Row(
                            children: [
                              Icon(Icons.volume_up_outlined, size: 20, color: isDark ? Colors.white70 : Colors.black87),
                              const SizedBox(width: 12),
                              Text('Listen', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'save',
                          child: Row(
                            children: [
                              Icon(Icons.bookmark_add_outlined, size: 20, color: isDark ? Colors.white70 : Colors.black87),
                              const SizedBox(width: 12),
                              Text('Save to Itinerary', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'report',
                          child: Row(
                            children: [
                              Icon(Icons.flag_outlined, size: 20, color: isDark ? Colors.white70 : Colors.black87),
                              const SizedBox(width: 12),
                              Text('Report issue', style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  if (isUser) ...[
                    _buildIconBtn(Icons.edit_rounded, () => _editPrompt(msg["text"]!)),
                    _buildIconBtn(Icons.copy_rounded, () => _copyToClipboard(msg["text"]!)),
                  ],
                  
                  Padding(
                    padding: EdgeInsets.only(left: isUser ? 0 : 8.0, right: isUser ? 8.0 : 0),
                    child: Text(timeString, style: TextStyle(fontSize: 10, color: Colors.grey[500])),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIconBtn(IconData icon, VoidCallback onTap) {
    return IconButton(
      icon: Icon(icon, size: 18, color: Colors.grey[500]),
      onPressed: onTap,
      constraints: const BoxConstraints(),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      splashRadius: 16,
    );
  }

  Widget _buildTypingIndicator(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: GestureDetector(
        onTap: _stopRequest,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.red)),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.stop_circle, color: Colors.red, size: 20),
              SizedBox(width: 8),
              Text('Stop generating', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea(bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(color: isDark ? Colors.black : Colors.white, border: Border(top: BorderSide(color: isDark ? Colors.grey[900]! : Colors.grey[200]!))),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: 'Type your question...',
                filled: true,
                fillColor: isDark ? Colors.grey[900] : Colors.grey[100],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sendMessage,
            child: CircleAvatar(radius: 24, backgroundColor: AppColors.primaryGreen, child: const Icon(Icons.send_rounded, color: Colors.white, size: 20)),
          ),
        ],
      ),
    );
  }
}