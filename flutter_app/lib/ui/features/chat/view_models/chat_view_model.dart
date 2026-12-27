import 'package:flutter/foundation.dart';

import '../../../../data/repositories/tutor_repository.dart';
import '../../../../domain/models/tutor_models.dart';

/// Manages Socratic AI Tutor chat state, active filters, and message history.
class ChatViewModel extends ChangeNotifier {
  ChatViewModel({required this._repository});

  final TutorRepository _repository;

  final List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => List.unmodifiable(_messages);

  bool _isSending = false;
  bool get isSending => _isSending;

  TutorMode _selectedMode = TutorMode.explain;
  TutorMode get selectedMode => _selectedMode;

  ExamType _selectedExam = ExamType.all;
  ExamType get selectedExam => _selectedExam;

  SubjectType _selectedSubject = SubjectType.all;
  SubjectType get selectedSubject => _selectedSubject;

  String? _lastError;
  String? get lastError => _lastError;

  Future<void> loadHistory() async {
    final saved = await _repository.getChatHistory();
    _messages
      ..clear()
      ..addAll(saved);
    notifyListeners();
  }

  void selectMode(TutorMode mode) {
    if (_selectedMode == mode) return;
    _selectedMode = mode;
    notifyListeners();
  }

  void selectExam(ExamType exam) {
    if (_selectedExam == exam) return;
    _selectedExam = exam;
    notifyListeners();
  }

  void selectSubject(SubjectType subject) {
    if (_selectedSubject == subject) return;
    _selectedSubject = subject;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _messages.clear();
    _lastError = null;
    await _repository.clearChatHistory();
    notifyListeners();
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || _isSending) return;

    final userMessage = ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      mode: _selectedMode,
      exam: _selectedExam,
      subject: _selectedSubject,
    );

    _messages.add(userMessage);
    _isSending = true;
    _lastError = null;
    notifyListeners();

    try {
      final baseUrl = await _repository.getBaseUrl();
      final result = await _repository.askTutor(
        baseUrl: baseUrl,
        message: text,
        mode: _selectedMode,
        exam: _selectedExam,
        subject: _selectedSubject,
      );

      final assistantMessage = ChatMessage(
        id: 'a_${DateTime.now().microsecondsSinceEpoch}',
        text: result.reply,
        isUser: false,
        timestamp: DateTime.now(),
        mode: _selectedMode,
        exam: _selectedExam,
        subject: _selectedSubject,
        references: result.references,
      );
      _messages.add(assistantMessage);
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      _lastError = message;
      _messages.add(
        ChatMessage(
          id: 'e_${DateTime.now().microsecondsSinceEpoch}',
          text:
              'Could not reach the tutor backend ($message).\n\n'
              'Tip: Check the API URL in Settings, or browse the offline '
              'NCERT Formula Bank tab anytime.',
          isUser: false,
          timestamp: DateTime.now(),
          mode: _selectedMode,
          isError: true,
        ),
      );
    } finally {
      _isSending = false;
      await _repository.saveChatHistory(_messages);
      notifyListeners();
    }
  }

  /// Extracts text/equations from an image via `/api/ocr` and automatically
  /// submits the extracted doubt to the Socratic tutor engine.
  Future<void> sendImageDoubt({
    required Uint8List imageBytes,
    required String fileName,
    String mimeType = 'image/jpeg',
    String caption = '',
  }) async {
    if (_isSending) return;

    _isSending = true;
    _lastError = null;
    _messages.add(
      ChatMessage(
        id: 'u_img_${DateTime.now().microsecondsSinceEpoch}',
        text: caption.trim().isEmpty
            ? 'Uploaded question photo: $fileName'
            : 'Uploaded question photo ($fileName): ${caption.trim()}',
        isUser: true,
        timestamp: DateTime.now(),
        mode: _selectedMode,
        exam: _selectedExam,
        subject: _selectedSubject,
      ),
    );
    notifyListeners();

    try {
      final baseUrl = await _repository.getBaseUrl();
      final ocr = await _repository.extractImageDoubt(
        baseUrl: baseUrl,
        imageBytes: imageBytes,
        mimeType: mimeType,
        caption: caption,
      );

      final prompt = ocr.formattedPrompt.trim();
      if (prompt.isEmpty) {
        _messages.add(
          ChatMessage(
            id: 'a_ocr_empty_${DateTime.now().microsecondsSinceEpoch}',
            text:
                'Photo received, but no readable question text was extracted. '
                'Try a clearer image or type the question below.',
            isUser: false,
            timestamp: DateTime.now(),
            mode: _selectedMode,
            isError: true,
          ),
        );
        return;
      }

      final result = await _repository.askTutor(
        baseUrl: baseUrl,
        message: prompt,
        mode: _selectedMode,
        exam: _selectedExam,
        subject: _selectedSubject,
      );

      _messages.add(
        ChatMessage(
          id: 'a_img_${DateTime.now().microsecondsSinceEpoch}',
          text:
              '${ocr.rawText.isNotEmpty ? "Extracted Question:\n${ocr.rawText}\n\n" : ""}'
              '${result.reply}',
          isUser: false,
          timestamp: DateTime.now(),
          mode: _selectedMode,
          exam: _selectedExam,
          subject: _selectedSubject,
          references: result.references,
        ),
      );
    } catch (error) {
      final message = error.toString().replaceFirst('Exception: ', '');
      _lastError = message;
      _messages.add(
        ChatMessage(
          id: 'e_img_${DateTime.now().microsecondsSinceEpoch}',
          text:
              'Could not process the uploaded image ($message).\n\n'
              'Ensure the FastAPI backend is running with GOOGLE_API_KEY configured '
              'for Gemini Vision OCR.',
          isUser: false,
          timestamp: DateTime.now(),
          mode: _selectedMode,
          isError: true,
        ),
      );
    } finally {
      _isSending = false;
      await _repository.saveChatHistory(_messages);
      notifyListeners();
    }
  }
}
