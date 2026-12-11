import 'package:material_ui/material_ui.dart';

import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';
import 'panel_parts.dart';

class QuizPanel extends StatelessWidget {
  final QuizController controller;

  const QuizPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        children: [
          const PanelTitle('Solar System Quiz'),
          const SizedBox(height: 20),
          if (controller.finished) _buildScoreCard() else _buildQuestionCard(),
        ],
      ),
    );
  }

  Widget _buildScoreCard() {
    final quizQuestions = controller.questions;
    final score = controller.score;
    final bestScore = controller.bestScore;
    final message = score == quizQuestions.length
        ? "Perfect score! You're a solar system expert! 🌟"
        : score >= quizQuestions.length / 2
        ? 'Good job! Keep learning about our solar system! 🌎'
        : 'Keep exploring and learning about our solar system! 🚀';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quiz Complete!', style: TextStyle(fontSize: 22, color: Colors.white)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: score / quizQuestions.length,
              minHeight: 8,
              backgroundColor: Colors.white12,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your score: $score out of ${quizQuestions.length}',
            style: const TextStyle(fontSize: 18, color: Colors.white),
          ),
          if (bestScore != null) ...[
            const SizedBox(height: 4),
            Text(
              bestScore == score && score > 0
                  ? 'That\'s your best score yet! 🏆'
                  : 'Best score: $bestScore out of ${quizQuestions.length}',
              style: const TextStyle(fontSize: 13, color: AppColors.primary),
            ),
          ],
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(color: AppColors.bodyText)),
          const SizedBox(height: 20),
          const Text(
            'Review Your Answers:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 12),
          ...List.generate(quizQuestions.length, (index) {
            final q = quizQuestions[index];
            final correct = controller.answerTo(index) == q.correctAnswer;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: correct
                    ? const Color(0xFF22C55E).withValues(alpha: 0.1)
                    : const Color(0xFFEF4444).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    q.question,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Your answer: ${controller.answerTo(index)}',
                    style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
                  ),
                  Text(
                    'Correct answer: ${q.correctAnswer}',
                    style: const TextStyle(color: AppColors.mutedText, fontSize: 13),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          FilledButton(onPressed: controller.restart, child: const Text('Try Again')),
        ],
      ),
    );
  }

  Widget _buildQuestionCard() {
    final quizQuestions = controller.questions;
    final q = controller.question;
    final answered = controller.answer;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: controller.index / quizQuestions.length,
              minHeight: 8,
              backgroundColor: Colors.white12,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            q.question,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
          ),
          const SizedBox(height: 16),
          ...q.options.map((option) {
            final isSelected = answered == option;
            final isCorrect = option == q.correctAnswer;
            Color? bg;
            const Color fg = Colors.white;
            if (answered != null && isSelected) {
              bg = isCorrect ? const Color(0xFF22C55E) : const Color(0xFFEF4444);
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: (answered != null && !isSelected) ? null : () => controller.select(option),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: bg,
                    foregroundColor: fg,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Text(option),
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton(onPressed: controller.isFirst ? null : controller.previous, child: const Text('Previous')),
              Text(
                'Question ${controller.index + 1} of ${quizQuestions.length}',
                style: const TextStyle(color: AppColors.mutedText),
              ),
              OutlinedButton(
                onPressed: answered == null ? null : controller.next,
                child: Text(controller.isLast ? 'Finish' : 'Next'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
