import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../domain/models/tutor_models.dart';

/// Stateless HTTP service communicating with the ErManower FastAPI backend.
class TutorApiService {
  TutorApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 45);

  String _normalizeBaseUrl(String baseUrl) {
    final trimmed = baseUrl.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  /// Checks `GET /api/health`.
  Future<BackendHealth> checkHealth(String baseUrl) async {
    final uri = Uri.parse('${_normalizeBaseUrl(baseUrl)}/api/health');
    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return BackendHealth.fromJson(decoded);
    }
    throw Exception('Health check failed (HTTP ${response.statusCode}).');
  }

  /// Sends a tutoring query to `POST /api/chat`.
  Future<ChatApiResult> sendMessage({
    required String baseUrl,
    required String message,
    required TutorMode mode,
    ExamType exam = ExamType.all,
    SubjectType subject = SubjectType.all,
  }) async {
    final uri = Uri.parse('${_normalizeBaseUrl(baseUrl)}/api/chat');
    final body = jsonEncode({
      'message': message,
      'mode': mode.apiValue,
      if (exam.queryParam != null) 'exam': exam.queryParam,
      if (subject.queryParam != null) 'subject': subject.queryParam,
    });

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Accept': 'application/json',
          },
          body: body,
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return ChatApiResult.fromJson(decoded);
    }

    String detail = 'HTTP ${response.statusCode}';
    try {
      final errorJson = jsonDecode(response.body) as Map<String, dynamic>;
      detail = (errorJson['detail'] as String?) ?? detail;
    } catch (_) {
      // Keep status code fallback when response body is not JSON.
    }
    throw Exception(detail);
  }

  /// Searches the NCERT / JEE Knowledge Bank via `GET /api/knowledge`.
  Future<List<KnowledgeItem>> searchKnowledge({
    required String baseUrl,
    String query = '',
    ExamType exam = ExamType.all,
    SubjectType subject = SubjectType.all,
    int topK = 20,
  }) async {
    final queryParameters = <String, String>{
      'query': query,
      'top_k': '$topK',
      if (exam.queryParam != null) 'exam': exam.queryParam!,
      if (subject.queryParam != null) 'subject': subject.queryParam!,
    };
    final uri = Uri.parse('${_normalizeBaseUrl(baseUrl)}/api/knowledge')
        .replace(queryParameters: queryParameters);

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final rawItems = (decoded['items'] as List<dynamic>?) ?? const [];
      return rawItems
          .whereType<Map<String, dynamic>>()
          .map(KnowledgeItem.fromJson)
          .toList();
    }
    throw Exception('Failed to load knowledge bank (HTTP ${response.statusCode}).');
  }

  /// Fetches 3-tier adaptive quiz questions from `GET /api/quizzes`.
  Future<List<QuizQuestion>> fetchQuizzes({
    required String baseUrl,
    QuizTier tier = QuizTier.all,
    SubjectType subject = SubjectType.all,
  }) async {
    final queryParameters = <String, String>{
      if (tier.value != null) 'tier': '${tier.value}',
      if (subject.queryParam != null) 'subject': subject.queryParam!,
    };
    final uri = Uri.parse('${_normalizeBaseUrl(baseUrl)}/api/quizzes')
        .replace(queryParameters: queryParameters.isEmpty ? null : queryParameters);

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 12));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final rawItems = (decoded['items'] as List<dynamic>?) ?? const [];
      return rawItems
          .whereType<Map<String, dynamic>>()
          .map(QuizQuestion.fromJson)
          .toList();
    }
    throw Exception('Failed to load quizzes (HTTP ${response.statusCode}).');
  }

  /// Sends an image (base64) to `POST /api/ocr` for Gemini Vision OCR extraction.
  Future<OcrResult> extractTextFromImage({
    required String baseUrl,
    required Uint8List imageBytes,
    String mimeType = 'image/jpeg',
    String caption = '',
  }) async {
    final uri = Uri.parse('${_normalizeBaseUrl(baseUrl)}/api/ocr');
    final body = jsonEncode({
      'image_base64': base64Encode(imageBytes),
      'mime_type': mimeType,
      'caption': caption,
    });

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Accept': 'application/json',
          },
          body: body,
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return OcrResult.fromJson(decoded);
    }

    String detail = 'HTTP ${response.statusCode}';
    try {
      final err = jsonDecode(response.body) as Map<String, dynamic>;
      detail = (err['detail'] as String?) ?? detail;
    } catch (_) {}
    throw Exception('OCR failed: $detail');
  }
}
