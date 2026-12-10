import 'package:dart_flutter_lab/screens/cat_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('tapping the cat alternates the label', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: CatPage())));
    expect(find.text('Привет, Flutter!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cat-image')));
    await tester.pump();
    expect(find.text('Это котик'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cat-image')));
    await tester.pump();
    expect(find.text('Привет, Flutter!'), findsOneWidget);
  });
}
