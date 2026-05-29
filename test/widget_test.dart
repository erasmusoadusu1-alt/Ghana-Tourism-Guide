import 'package:flutter_test/flutter_test.dart';

import 'package:tourism_guid/main.dart';

void main() {
  testWidgets('Tourism Guide app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TourismGuideApp());

    // Verify that the app title is shown
    expect(find.text('Tourism Guide'), findsOneWidget);

    // Verify that some places are displayed
    expect(find.text('Eiffel Tower'), findsOneWidget);
    expect(find.text('Paris, France'), findsOneWidget);
  });
}
