import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- ADDED FIREBASE AUTH

class AIService {
  // 🔴 IMPORTANT: Put your active API key here!
  static const String _apiKey = 'AIzaSyB_rc2mM5dsPotGPnj4lhp0BlJgC04rWfo';
  
  ChatSession? _chatSession; 
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<String> getTravelAdviceStream(String userPrompt, String currentChatId, List<String> availablePlaceNames) async* {
    
    // Check if the user is currently logged in
    final bool isLoggedIn = FirebaseAuth.instance.currentUser != null;

    // 1. Save user prompt ONLY if logged in
    if (isLoggedIn) {
      try {
        await _firestore.collection('chats').doc(currentChatId).collection('messages').add({
          'text': userPrompt,
          'sender': 'user',
          'timestamp': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        debugPrint("Firestore save error: $e");
      }
    }

    // 2. Initialize Model
    if (_chatSession == null) {
      final approvedPlacesList = availablePlaceNames.isNotEmpty 
          ? availablePlaceNames.join(', ') 
          : "Database is currently loading";

      final model = GenerativeModel(
        model: 'gemini-2.5-flash', 
        apiKey: _apiKey, 
        systemInstruction: Content.system(
          "You are 'Chat GTG', the AI assistant for the Ghana Tourism Guide app. "
          "RULE 1: You are a highly intelligent, general-purpose AI. Answer ANY general knowledge, math, science, coding, or casual questions normally and accurately. "
          "RULE 2: HOWEVER, if the user asks about tourism, travel planning, tourist sites, nature, or beaches IN GHANA, you must act as a strict Ghana Tourism Guide. "
          "RULE 3: For Ghana tourism requests, YOU MUST STRICTLY ONLY RECOMMEND PLACES FROM THIS EXACT LIST: [$approvedPlacesList]. "
          "RULE 4: If they ask for a Ghana destination not on the list, politely explain it is not featured in the app yet, and suggest a great alternative that IS on the list. "
          "Format your answers cleanly for mobile screens using bullet points and emojis."
        ),
      );
      _chatSession = model.startChat();
    }

    // 3. STREAM the response
    try {
      final responseStream = _chatSession!.sendMessageStream(Content.text(userPrompt));
      String fullResponse = "";

      await for (final chunk in responseStream) {
        final chunkText = chunk.text ?? "";
        fullResponse += chunkText;
        yield chunkText; 
      }

      // 4. Save completed response ONLY if logged in
      if (isLoggedIn) {
        try {
          await _firestore.collection('chats').doc(currentChatId).collection('messages').add({
            'text': fullResponse,
            'sender': 'ai',
            'timestamp': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          debugPrint("Firestore save error: $e");
        }
      }
      
    } catch (e) {
      debugPrint("Streaming Error: $e");
      yield "\n[Error: Connection failed. Check your internet or API limits.]";
    }
  }
}