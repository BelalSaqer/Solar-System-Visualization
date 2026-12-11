import 'dart:async';

import '../models/quiz_question.dart';
import '../services/preferences_store.dart';
import 'controller.dart';

/// One run through the quiz. It lives as long as the app, so closing the panel
/// keeps the answers.
class QuizController extends Controller {
  final List<QuizQuestion> questions;
  final PreferencesStore _preferences;

  QuizController({required this.questions, required this._preferences})
    : _answers = List.filled(questions.length, null) {
    unawaited(_loadBestScore());
  }

  final List<String?> _answers;

  int _index = 0;
  int get index => _index;
  QuizQuestion get question => questions[_index];
  String? get answer => _answers[_index];
  bool get isFirst => _index == 0;
  bool get isLast => _index == questions.length - 1;

  bool _finished = false;
  bool get finished => _finished;

  /// The best score so far, including the run just finished. Null until one is known.
  int? _bestScore;
  int? get bestScore => _bestScore;

  int get score => [
    for (final (i, question) in questions.indexed)
      if (_answers[i] == question.correctAnswer) question,
  ].length;

  String? answerTo(int index) => _answers[index];

  /// Answers the current question. The first answer counts.
  void select(String option) {
    if (answer != null || _finished) return;
    _answers[_index] = option;
    notifyListeners();
  }

  /// Goes to the next question, or finishes after the last one.
  void next() {
    if (answer == null || _finished) return;
    if (isLast) {
      _finish();
    } else {
      _index++;
    }
    notifyListeners();
  }

  void previous() {
    if (isFirst || _finished) return;
    _index--;
    notifyListeners();
  }

  void restart() {
    _answers.fillRange(0, _answers.length, null);
    _index = 0;
    _finished = false;
    notifyListeners();
  }

  void _finish() {
    _finished = true;
    final finalScore = score;
    _raiseBestScore(finalScore);
    unawaited(_record(finalScore));
  }

  Future<void> _loadBestScore() async {
    _raiseBestScore(await attempt(_preferences.loadBestScore));
    notifyListeners();
  }

  Future<void> _record(int score) async {
    _raiseBestScore(await attempt(() => _preferences.recordScore(score)));
    notifyListeners();
  }

  void _raiseBestScore(int? score) {
    if (score != null && score > (_bestScore ?? -1)) _bestScore = score;
  }
}
