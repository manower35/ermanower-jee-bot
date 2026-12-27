import 'package:flutter/foundation.dart';

import '../../../../data/repositories/tutor_repository.dart';
import '../../../../domain/models/tutor_models.dart';

/// Manages searching and filtering the NCERT / 10-Year PYQ Knowledge Bank.
class KnowledgeViewModel extends ChangeNotifier {
  KnowledgeViewModel({required this._repository});

  final TutorRepository _repository;

  List<KnowledgeItem> _items = const [];
  List<KnowledgeItem> get items => _items;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isOffline = false;
  bool get isOffline => _isOffline;

  String _query = '';
  String get query => _query;

  ExamType _selectedExam = ExamType.all;
  ExamType get selectedExam => _selectedExam;

  SubjectType _selectedSubject = SubjectType.all;
  SubjectType get selectedSubject => _selectedSubject;

  Future<void> loadItems() async {
    _isLoading = true;
    notifyListeners();

    try {
      final baseUrl = await _repository.getBaseUrl();
      final result = await _repository.searchKnowledge(
        baseUrl: baseUrl,
        query: _query,
        exam: _selectedExam,
        subject: _selectedSubject,
      );
      _items = result.items;
      _isOffline = result.isOffline;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateQuery(String value) async {
    _query = value;
    await loadItems();
  }

  Future<void> selectExam(ExamType exam) async {
    if (_selectedExam == exam) return;
    _selectedExam = exam;
    await loadItems();
  }

  Future<void> selectSubject(SubjectType subject) async {
    if (_selectedSubject == subject) return;
    _selectedSubject = subject;
    await loadItems();
  }
}
