import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trip_share_app/screens/welcome_screen.dart';

void main() {
  Future<List<int>> pump(WidgetTester tester) async {
    final entered = <int>[];
    await tester.pumpWidget(
      MaterialApp(home: WelcomeScreen(onEnter: () => entered.add(1))),
    );
    return entered;
  }

  final handle = find.byIcon(Icons.arrow_forward_rounded);

  testWidgets('sliding across enters once', (tester) async {
    final entered = await pump(tester);
    await tester.drag(handle, const Offset(700, 0));
    await tester.pumpAndSettle();
    expect(entered, hasLength(1));
  });

  testWidgets('a short slide springs back', (tester) async {
    final entered = await pump(tester);
    final start = tester.getCenter(handle);
    await tester.drag(handle, const Offset(120, 0));
    await tester.pumpAndSettle();
    expect(entered, isEmpty);
    expect(tester.getCenter(handle), start);
  });

  testWidgets('tapping also enters', (tester) async {
    final entered = await pump(tester);
    await tester.tap(find.text('Slide to Enter'));
    await tester.pumpAndSettle();
    expect(entered, hasLength(1));
  });
}
