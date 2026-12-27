import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/models/tutor_models.dart';
import '../services/local_storage_service.dart';
import '../services/tutor_api_service.dart';
import 'offline_knowledge_data.dart';
import 'offline_quiz_data.dart';

/// Repository acting as the single source of truth for chat, knowledge bank,
/// and user preferences with graceful offline fallback for knowledge search.
class TutorRepository {
  TutorRepository({
    required this._apiService,
    required this._storageService,
  });

  final TutorApiService _apiService;
  final LocalStorageService _storageService;

  Future<String> getBaseUrl() => _storageService.loadBaseUrl();
  Future<void> setBaseUrl(String url) => _storageService.saveBaseUrl(url);

  Future<ThemeMode> getThemeMode() => _storageService.loadThemeMode();
  Future<void> setThemeMode(ThemeMode mode) =>
      _storageService.saveThemeMode(mode);

  Future<List<ChatMessage>> getChatHistory() =>
      _storageService.loadChatHistory();
  Future<void> saveChatHistory(List<ChatMessage> messages) =>
      _storageService.saveChatHistory(messages);
  Future<void> clearChatHistory() => _storageService.clearChatHistory();

  Future<BackendHealth> checkHealth(String baseUrl) =>
      _apiService.checkHealth(baseUrl);

  Future<ChatApiResult> askTutor({
    required String baseUrl,
    required String message,
    required TutorMode mode,
    ExamType exam = ExamType.all,
    SubjectType subject = SubjectType.all,
  }) {
    return _apiService.sendMessage(
      baseUrl: baseUrl,
      message: message,
      mode: mode,
      exam: exam,
      subject: subject,
    );
  }

  /// Queries the backend knowledge bank, falling back to the bundled offline
  /// NCERT/JEE cards when the server is unreachable.
  Future<({List<KnowledgeItem> items, bool isOffline})> searchKnowledge({
    required String baseUrl,
    String query = '',
    ExamType exam = ExamType.all,
    SubjectType subject = SubjectType.all,
  }) async {
    try {
      final remote = await _apiService.searchKnowledge(
        baseUrl: baseUrl,
        query: query,
        exam: exam,
        subject: subject,
      );
      return (items: remote, isOffline: false);
    } catch (_) {
      final filtered = _filterOffline(query: query, exam: exam, subject: subject);
      return (items: filtered, isOffline: true);
    }
  }

  List<KnowledgeItem> _filterOffline({
    required String query,
    required ExamType exam,
    required SubjectType subject,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    return offlineKnowledgeBank.where((item) {
      if (subject != SubjectType.all &&
          item.subject.toLowerCase() != subject.apiValue.toLowerCase()) {
        return false;
      }
      if (exam != ExamType.all && item.exam != exam.apiValue) {
        return false;
      }
      if (normalizedQuery.isEmpty) return true;
      return item.topic.toLowerCase().contains(normalizedQuery) ||
          item.content.toLowerCase().contains(normalizedQuery) ||
          item.subject.toLowerCase().contains(normalizedQuery) ||
          item.source.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  Future<QuizStats> getQuizStats() => _storageService.loadQuizStats();
  Future<void> saveQuizStats(QuizStats stats) =>
      _storageService.saveQuizStats(stats);
  Future<void> resetQuizStats() => _storageService.resetQuizStats();

  /// Loads 3-tier adaptive quizzes from the backend, falling back to the
  /// bundled offline quiz bank if the server is unreachable.
  Future<({List<QuizQuestion> items, bool isOffline})> loadQuizzes({
    required String baseUrl,
    QuizTier tier = QuizTier.all,
    SubjectType subject = SubjectType.all,
  }) async {
    try {
      final remote = await _apiService.fetchQuizzes(
        baseUrl: baseUrl,
        tier: tier,
        subject: subject,
      );
      if (remote.isNotEmpty) {
        return (items: remote, isOffline: false);
      }
    } catch (_) {
      // Fall back to bundled questions below.
    }

    final filtered = offlineQuizBank.where((q) {
      if (tier.value != null && q.tier != tier.value) return false;
      if (subject != SubjectType.all &&
          q.subject.toLowerCase() != subject.apiValue.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();
    return (items: filtered, isOffline: true);
  }

  Future<OcrResult> extractImageDoubt({
    required String baseUrl,
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
    String caption = '',
  }) {
    return _apiService.extractTextFromImage(
      baseUrl: baseUrl,
      imageBytes: imageBytes,
      mimeType: mimeType,
      caption: caption,
    );
  }
}
