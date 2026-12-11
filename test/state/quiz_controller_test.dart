import 'package:flutter_test/flutter_test.dart';
import 'package:solar_system_flutter/data/quiz_data.dart';
import 'package:solar_system_flutter/state/quiz_controller.dart';

import '../support/fakes.dart';

void main() {
  QuizController controller([FakePreferences? preferences]) {
    final result = QuizController(questions: quizQuestions, preferences: preferences ?? FakePreferences());
    addTearDown(result.dispose);
    return result;
  }

  /// Answers every question, the first [correct] of them correctly.
  void play(QuizController quiz, {required int correct}) {
    for (var i = 0; i < quizQuestions.length; i++) {
      final question = quiz.question;
      quiz
        ..select(i < correct ? question.correctAnswer : question.options.firstWhere((o) => o != question.correctAnswer))
        ..next();
    }
  }

  test('scores a full run and remembers the best', () async {
    final preferences = FakePreferences(bestScore: 4);
    final quiz = controller(preferences);
    await pumpEventQueue();
    expect(quiz.bestScore, 4);

    play(quiz, correct: 7);
    await pumpEventQueue();

    expect(quiz.finished, isTrue);
    expect(quiz.score, 7);
    expect(quiz.bestScore, 7);
    expect(preferences.bestScore, 7);
  });

  test('a worse run keeps the best score', () async {
    final preferences = FakePreferences(bestScore: 9);
    final quiz = controller(preferences);
    play(quiz, correct: 2);
    await pumpEventQueue();
    expect(quiz.score, 2);
    expect(quiz.bestScore, 9);
    expect(preferences.bestScore, 9);
  });

  test('only the first answer counts', () {
    final quiz = controller();
    final question = quiz.question;
    final wrong = question.options.firstWhere((o) => o != question.correctAnswer);
    quiz
      ..select(wrong)
      ..select(question.correctAnswer);
    expect(quiz.answer, wrong);
    expect(quiz.score, 0);
  });

  test('needs an answer to go on, and goes back without losing one', () {
    final quiz = controller()..next();
    expect(quiz.index, 0);

    final answer = quiz.question.options.first;
    quiz
      ..select(answer)
      ..next();
    expect(quiz.index, 1);
    quiz.previous();
    expect(quiz.answer, answer);
    quiz.previous();
    expect(quiz.index, 0);
  });

  test('restarts from the first question', () {
    final quiz = controller();
    play(quiz, correct: 10);
    quiz.restart();
    expect(quiz.finished, isFalse);
    expect(quiz.index, 0);
    expect(quiz.answer, isNull);
    expect(quiz.score, 0);
  });

  test('works without storage', () async {
    final quiz = controller(FakePreferences()..broken = true);
    play(quiz, correct: 3);
    await pumpEventQueue();
    expect(quiz.finished, isTrue);
    expect(quiz.bestScore, 3);
  });
}
