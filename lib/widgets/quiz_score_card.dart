import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
    final l10n = context.l10n;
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
              SectionTitle(l10n.quizComplete),
              Text(l10n.yourScore(score, total), style: const TextStyle(fontSize: 18)),
              if (controller.bestScore case final best?)
                _BestScore(best == score && score > 0 ? l10n.bestScoreYet : l10n.bestScore(best, total)),
              Text(
                score == total
                    ? l10n.scorePerfect
                    : score >= total / 2
                    ? l10n.scoreGood
                    : l10n.scoreLow,
                style: const TextStyle(color: AppColors.bodyText),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: controller.restart, child: Text(l10n.tryAgain)),
        const SizedBox(height: 24),
        SectionTitle(l10n.reviewAnswers),
        const SizedBox(height: 12),
        for (final (index, question) in questions.indexed)
          _ReviewedAnswer(question: question, answer: controller.answerTo(index)!),
      ],
    );
  }
}

class _BestScore extends StatelessWidget {
  final String text;

  const _BestScore(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 6,
      children: [
        const Icon(Icons.emoji_events_outlined, size: 20, color: AppColors.accent),
        Expanded(
          child: Text(text, style: const TextStyle(color: AppColors.accent)),
        ),
      ],
    );
  }
}

class _ReviewedAnswer extends StatelessWidget {
  final QuizQuestion question;
  final String answer;

  const _ReviewedAnswer({required this.question, required this.answer});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                semanticLabel: correct ? l10n.correctLabel : l10n.wrongLabel,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(l10n.content.questions[question.id]!, style: const TextStyle(fontWeight: FontWeight.w500)),
                  Text(l10n.yourAnswer(l10n.content.planetName(answer)), style: answerStyle),
                  if (!correct)
                    Text(l10n.correctAnswer(l10n.content.planetName(question.correctAnswer)), style: answerStyle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
