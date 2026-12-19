class QuizQuestion {
  /// Finds the question's text in `AppContent`.
  final String id;

  /// Names of planets, as in `Planet.name`.
  final List<String> options;
  final String correctAnswer;

  const QuizQuestion({required this.id, required this.options, required this.correctAnswer});
}
