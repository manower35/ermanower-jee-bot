import 'package:flutter/foundation.dart';

import '../../../../data/repositories/tutor_repository.dart';
import '../../../../domain/models/tutor_models.dart';

/// Manages adaptive 3-tier quiz questions, hints, grading, and streak stats.
class QuizViewModel extends ChangeNotifier {
  QuizViewModel({required this._repository});

  final TutorRepository _repository;

  List<QuizQuestion> _questions = const [];
  List<QuizQuestion> get questions => _questions;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  QuizQuestion? get currentQuestion =>
      _questions.isEmpty ? null : _questions[_currentIndex % _questions.length];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isOffline = false;
  bool get isOffline => _isOffline;

  QuizTier _selectedTier = QuizTier.all;
  QuizTier get selectedTier => _selectedTier;

  SubjectType _selectedSubject = SubjectType.all;
  SubjectType get selectedSubject => _selectedSubject;

  String? _selectedOption;
  String? get selectedOption => _selectedOption;

  bool _showHint = false;
  bool get showHint => _showHint;

  QuizStats _stats = const QuizStats();
  QuizStats get stats => _stats;

  bool get isAnswered => _selectedOption != null;

  Future<void> init() async {
    _stats = await _repository.getQuizStats();
    await loadQuestions();
  }

  Future<void> loadQuestions() async {
    _isLoading = true;
    _selectedOption = null;
    _showHint = false;
    notifyListeners();

    try {
      final baseUrl = await _repository.getBaseUrl();
      final result = await _repository.loadQuizzes(
        baseUrl: baseUrl,
        tier: _selectedTier,
        subject: _selectedSubject,
      );
      _questions = result.items;
      _isOffline = result.isOffline;
      _currentIndex = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> selectTier(QuizTier tier) async {
    if (_selectedTier == tier) return;
    _selectedTier = tier;
    await loadQuestions();
  }

  Future<void> selectSubject(SubjectType subject) async {
    if (_selectedSubject == subject) return;
    _selectedSubject = subject;
    await loadQuestions();
  }

  void toggleHint() {
    _showHint = !_showHint;
    notifyListeners();
  }

  Future<void> submitAnswer(String optionKey) async {
    final question = currentQuestion;
    if (question == null || isAnswered) return;

    _selectedOption = optionKey;
    final isCorrect = optionKey == question.correct;
    _stats = _stats.recordAnswer(isCorrect: isCorrect);
    notifyListeners();
    await _repository.saveQuizStats(_stats);
  }

  void nextQuestion() {
    if (_questions.isEmpty) return;
    _currentIndex = (_currentIndex + 1) % _questions.length;
    _selectedOption = null;
    _showHint = false;
    notifyListeners();
  }

  Future<void> resetStats() async {
    _stats = const QuizStats();
    await _repository.resetQuizStats();
    notifyListeners();
  }
}
