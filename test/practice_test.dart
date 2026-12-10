import 'package:dart_flutter_lab/arna_mini.dart';
import 'package:dart_flutter_lab/data/ent_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('every subject has a lesson and a valid practice question', () {
    for (final subject in subjects) {
      expect(
        topicLessons.any((lesson) => lesson.subject == subject.id),
        isTrue,
      );
      final questions = practiceQuestions.where((q) => q.subject == subject.id);
      expect(questions.length, greaterThanOrEqualTo(5));
      for (final question in questions) {
        expect(question.options.length, 4);
        expect(question.explanation, isNotEmpty);
        expect(
          question.correctIndex,
          inInclusiveRange(0, question.options.length - 1),
        );
      }
    }
  });

  testWidgets('a practice answer reveals its explanation', (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const ArnaMini(firebaseReady: false));
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.quiz_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('√50 − √18 + √8 = ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('answer-1')));
    await tester.pumpAndSettle();
    expect(find.text('Верно! Мяу!'), findsOneWidget);
    expect(find.textContaining('Получается 4√2.'), findsOneWidget);
  });
}
