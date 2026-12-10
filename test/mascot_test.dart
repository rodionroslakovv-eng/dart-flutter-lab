import 'package:dart_flutter_lab/screens/mascot_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('cat toggles its label and stays 42 px from the bottom', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MascotPage())),
    );
    final cat = find.byKey(const Key('mascot-image'));
    final positioned = tester.widget<Positioned>(
      find.ancestor(of: cat, matching: find.byType(Positioned)).first,
    );
    expect(positioned.bottom, 42);
    expect(find.text('Твой помощник в подготовке'), findsOneWidget);
    await tester.tap(cat);
    await tester.pump();
    expect(find.text('Это котик'), findsOneWidget);
    await tester.tap(cat);
    await tester.pump();
    expect(find.text('Твой помощник в подготовке'), findsOneWidget);
  });
}
