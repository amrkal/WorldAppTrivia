import 'package:flutter_test/flutter_test.dart';

import 'package:world_quiz_app/main.dart';

void main() {
  testWidgets('App loads menu screen by default', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('🌍 Choose Game Mode'), findsOneWidget);
    expect(find.text('🎯 Quiz Game'), findsOneWidget);
    expect(find.text('📊 Compare Game'), findsOneWidget);
    expect(find.text('✍️ Write Quiz'), findsOneWidget);
    expect(find.text('🏁 Write Race'), findsOneWidget);
  });
}
