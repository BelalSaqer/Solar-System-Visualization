import 'package:material_ui/material_ui.dart';

import '../models/quiz_question.dart';
import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';
import 'panel_parts.dart';

/// The score, and every question with the given and the right answer.
class QuizScoreCard extends StatelessWidget {
  final QuizController controller;

  const QuizScoreCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final questions = controller.questions;
    final total = questions.length;
    final score = controller.score;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const SectionTitle('Quiz Complete!'),
              Text('Your score: $score out of $total', style: const TextStyle(fontSize: 18)),
              if (controller.bestScore case final best?)
                _BestScore(isThisOne: best == score && score > 0, best: '$best out of $total'),
              Text(
                score == total
                    ? "Perfect score! You're a solar system expert!"
                    : score >= total / 2
                    ? 'Good job! Keep learning about our solar system!'
                    : 'Keep exploring and learning about our solar system!',
                style: const TextStyle(color: AppColors.bodyText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: controller.restart, child: const Text('Try Again')),
        const SizedBox(height: 24),
        const SectionTitle('Review Your Answers'),
        const SizedBox(height: 12),
        for (final (index, question) in questions.indexed)
          _ReviewedAnswer(question: question, answer: controller.answerTo(index)),
      ],
    );
  }
}

class _BestScore extends StatelessWidget {
  final bool isThisOne;
  final String best;

  const _BestScore({required this.isThisOne, required this.best});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6,
      children: [
        const Icon(Icons.emoji_events_outlined, size: 20, color: AppColors.accent),
        Expanded(
          child: Text(
            isThisOne ? "That's your best score yet!" : 'Best score: $best',
            style: const TextStyle(color: AppColors.accent),
          ),
        ),
      ],
    );
  }
}

class _ReviewedAnswer extends StatelessWidget {
  final QuizQuestion question;
  final String? answer;

  const _ReviewedAnswer({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    final correct = answer == question.correctAnswer;
    const answerStyle = TextStyle(color: AppColors.bodyText, fontSize: 14, height: 1.4);
    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.raisedSurface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: correct ? AppColors.correct : AppColors.wrong),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            CircleAvatar(
              radius: 10,
              backgroundColor: correct ? AppColors.correct : AppColors.wrong,
              child: Icon(
                correct ? Icons.check : Icons.close,
                size: 14,
                color: AppColors.text,
                semanticLabel: correct ? 'Correct:' : 'Wrong:',
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(question.question, style: const TextStyle(fontWeight: FontWeight.w500)),
                  Text('Your answer: $answer', style: answerStyle),
                  if (!correct) Text('Correct answer: ${question.correctAnswer}', style: answerStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
