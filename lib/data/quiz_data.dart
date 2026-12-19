import '../models/quiz_question.dart';

const List<QuizQuestion> quizQuestions = [
  QuizQuestion(id: 'redPlanet', options: ['Venus', 'Mars', 'Jupiter', 'Mercury'], correctAnswer: 'Mars'),
  QuizQuestion(id: 'largest', options: ['Saturn', 'Neptune', 'Jupiter', 'Uranus'], correctAnswer: 'Jupiter'),
  QuizQuestion(id: 'closest', options: ['Venus', 'Earth', 'Mars', 'Mercury'], correctAnswer: 'Mercury'),
  QuizQuestion(id: 'mostMoons', options: ['Jupiter', 'Saturn', 'Uranus', 'Neptune'], correctAnswer: 'Saturn'),
  QuizQuestion(id: 'brightestRings', options: ['Jupiter', 'Saturn', 'Uranus', 'Neptune'], correctAnswer: 'Saturn'),
  QuizQuestion(id: 'hottest', options: ['Mercury', 'Venus', 'Mars', 'Jupiter'], correctAnswer: 'Venus'),
  QuizQuestion(id: 'onItsSide', options: ['Neptune', 'Uranus', 'Mars', 'Saturn'], correctAnswer: 'Uranus'),
  QuizQuestion(id: 'clockwise', options: ['Mars', 'Venus', 'Mercury', 'Jupiter'], correctAnswer: 'Venus'),
  QuizQuestion(id: 'greatRedSpot', options: ['Mars', 'Saturn', 'Jupiter', 'Neptune'], correctAnswer: 'Jupiter'),
  QuizQuestion(id: 'earthsTwin', options: ['Mars', 'Venus', 'Mercury', 'Uranus'], correctAnswer: 'Venus'),
];
