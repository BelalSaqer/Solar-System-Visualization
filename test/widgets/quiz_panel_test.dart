import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:solar_system_flutter/data/quiz_data.dart';
import 'package:solar_system_flutter/state/quiz_controller.dart';
import 'package:solar_system_flutter/widgets/quiz_panel.dart';

import '../support/app.dart';
import '../support/fakes.dart';

void main() {
  late FakePreferences preferences;

  setUp(() => preferences = FakePreferences());

  Future<void> showQuiz(WidgetTester tester, {Size size = phone, double textScale = 1}) async {
    useScreen(tester, size, textScale: textScale);
    final quiz = QuizController(questions: quizQuestions, preferences: preferences);
    addTearDown(quiz.dispose);
    await tester.pumpWidget(inApp(QuizPanel(controller: quiz)));
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pump();
    await tester.tap(find.text(text).first);
    await tester.pump();
  }

  Future<void> answerAll(WidgetTester tester, {required int wrong}) async {
    for (final (index, question) in quizQuestions.indexed) {
      expect(find.text('Question ${index + 1} of 10'), findsOneWidget);
      final right = question.correctAnswer;
      await tap(tester, index < wrong ? question.options.firstWhere((option) => option != right) : right);
      await tap(tester, index == 9 ? 'Finish' : 'Next');
    }
  }

  testWidgets('says in words and with icons whether an answer is right', (tester) async {
    await showQuiz(tester);
    await tap(tester, 'Mars');
    expect(find.text('Correct'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tap(tester, 'Next');
    await tap(tester, 'Saturn');
    expect(find.text('Not quite: the answer is Jupiter'), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('Next waits for an answer, and the first answer counts', (tester) async {
    await showQuiz(tester);
    await tap(tester, 'Next');
    expect(find.text('Question 1 of 10'), findsOneWidget);

    await tap(tester, 'Venus');
    await tap(tester, 'Mars');
    expect(find.text('Not quite: the answer is Mars'), findsOneWidget);
  });

  testWidgets('can be played to the end and again', (tester) async {
    await showQuiz(tester);
    await answerAll(tester, wrong: 3);

    expect(find.text('Your score: 7 out of 10'), findsOneWidget);
    expect(find.text("That's your best score yet!"), findsOneWidget);
    expect(preferences.bestScore, 7);

    await tap(tester, 'Try Again');
    await answerAll(tester, wrong: 5);
    expect(find.text('Your score: 5 out of 10'), findsOneWidget);
    expect(find.text('Best score: 7 out of 10'), findsOneWidget);
    expect(preferences.bestScore, 7);
  });

  testWidgets('reviews every answer', (tester) async {
    await showQuiz(tester, size: const Size(390, 2400));
    await answerAll(tester, wrong: 1);
    expect(find.textContaining('Your answer: '), findsNWidgets(10));
    expect(find.text('Correct answer: Mars'), findsOneWidget);
  });

  for (final size in allScreens) {
    testWidgets('fits $size with large text', (tester) async {
      await showQuiz(tester, size: size, textScale: 2);
      await answerAll(tester, wrong: 2);
      expect(find.text('Your score: 8 out of 10'), findsOneWidget);
    });
  }
}
