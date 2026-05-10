import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Material yerleşimi oluşturulabilmeli', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('pomodoro'),
        ),
      ),
    );

    expect(find.text('pomodoro'), findsOneWidget);
  });
}
