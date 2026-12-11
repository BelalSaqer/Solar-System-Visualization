import 'package:material_ui/material_ui.dart';

import '../state/quiz_controller.dart';
import '../theme/app_theme.dart';
import 'panel_parts.dart';
import 'quiz_score_card.dart';

class QuizPanel extends StatelessWidget {
  final QuizController controller;

  const QuizPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          const PanelTitle('Solar System Quiz'),
          const SizedBox(height: 16),
          _buildProgress(),
          const SizedBox(height: 16),
          if (controller.finished) QuizScoreCard(controller: controller) else _QuestionCard(controller: controller),
        ],
      ),
    );
  }

  /// How many questions are answered.
  Widget _buildProgress() {
    final done = controller.index + (controller.answer == null ? 0 : 1);
    return LinearProgressIndicator(
      value: done / controller.questions.length,
      minHeight: 8,
      borderRadius: BorderRadius.circular(8),
      backgroundColor: Colors.white12,
      semanticsLabel: 'Quiz progress',
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final QuizController controller;

  const _QuestionCard({required this.controller});

  /// Goes to another question, and scrolls back to where it starts.
  void _go(BuildContext context, VoidCallback move) {
    move();
    final scroll = PrimaryScrollController.maybeOf(context);
    if (scroll != null && scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final question = controller.question;
    final answer = controller.answer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Read out when the next question appears.
        MergeSemantics(
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  'Question ${controller.index + 1} of ${controller.questions.length}',
                  style: const TextStyle(color: AppColors.mutedText, fontSize: 14),
                ),
                SectionTitle(question.question),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (final option in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionButton(
              option: option,
              chosen: option == answer,
              // The right option is also marked after a wrong answer.
              revealedAsCorrect: answer != null && option == question.correctAnswer,
              onPressed: answer == null || option == answer ? () => controller.select(option) : null,
            ),
          ),
        if (answer != null) _Feedback(correct: answer == question.correctAnswer, correctAnswer: question.correctAnswer),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: controller.isFirst ? null : () => _go(context, controller.previous),
              child: const Text('Previous'),
            ),
            FilledButton(
              onPressed: answer == null ? null : () => _go(context, controller.next),
              child: Text(controller.isLast ? 'Finish' : 'Next'),
            ),
          ],
        ),
      ],
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String option;
  final bool chosen;
  final bool revealedAsCorrect;
  final VoidCallback? onPressed;

  const _OptionButton({
    required this.option,
    required this.chosen,
    required this.revealedAsCorrect,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isWrong = chosen && !revealedAsCorrect;
    final fill = revealedAsCorrect
        ? AppColors.correct
        : isWrong
        ? AppColors.wrong
        : null;
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: fill,
        disabledBackgroundColor: fill,
        foregroundColor: AppColors.text,
        // The options that weren't chosen stay readable.
        disabledForegroundColor: fill == null ? AppColors.bodyText : AppColors.text,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          if (revealedAsCorrect) const Icon(Icons.check_circle, size: 20, semanticLabel: 'Correct answer:'),
          if (isWrong) const Icon(Icons.cancel, size: 20, semanticLabel: 'Your answer, wrong:'),
          Flexible(child: Text(option, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  final bool correct;
  final String correctAnswer;

  const _Feedback({required this.correct, required this.correctAnswer});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: 8,
        children: [
          Icon(
            correct ? Icons.check_circle_outline : Icons.highlight_off,
            color: correct ? AppColors.text : AppColors.errorText,
          ),
          Expanded(
            child: Text(
              correct ? 'Correct' : 'Not quite: the answer is $correctAnswer',
              style: const TextStyle(color: AppColors.text, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
