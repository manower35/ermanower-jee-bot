import 'package:flutter/foundation.dart';

/// Supported target entrance exams matching backend `database.VALID_EXAMS`.
enum ExamType {
  all('ALL', 'All Exams'),
  jeeMain('JEE_MAIN', 'JEE Main'),
  jeeAdvanced('JEE_ADVANCED', 'JEE Advanced'),
  tgEapcet('TG_EAPCET', 'TG EAPCET'),
  ipeBoard('IPE_BOARD', 'IPE Board');

  const ExamType(this.apiValue, this.label);
  final String apiValue;
  final String label;

  String? get queryParam => this == ExamType.all ? null : apiValue;

  static ExamType fromApi(String? value) {
    return ExamType.values.firstWhere(
      (e) => e.apiValue == value,
      orElse: () => ExamType.all,
    );
  }
}

/// Supported subjects matching backend `database.VALID_SUBJECTS` plus Biology.
enum SubjectType {
  all('ALL', 'All Subjects'),
  maths('Maths', 'Maths'),
  physics('Physics', 'Physics'),
  chemistry('Chemistry', 'Chemistry'),
  biology('Biology', 'Biology');

  const SubjectType(this.apiValue, this.label);
  final String apiValue;
  final String label;

  String? get queryParam => this == SubjectType.all ? null : apiValue;

  static SubjectType fromApi(String? value) {
    return SubjectType.values.firstWhere(
      (s) => s.apiValue.toLowerCase() == value?.toLowerCase(),
      orElse: () => SubjectType.all,
    );
  }
}

/// Specialized tutoring modes matching backend `api.MODE_PREFIXES`.
enum TutorMode {
  explain('explain', 'Explain', 'Socratic concept walkthrough'),
  formula('formula', 'Formula', 'Cheat sheet & SI units'),
  trick('trick', 'Speed Trick', '10-second exam shortcuts'),
  compare('compare', 'Compare', 'Distinguish two concepts'),
  mistakes('mistakes', 'Traps', 'Common negative-marking traps'),
  mindmap('mindmap', 'Mind Map', 'Visual concept hierarchy'),
  proof('proof', 'Proof', 'Step-by-step derivation');

  const TutorMode(this.apiValue, this.label, this.subtitle);
  final String apiValue;
  final String label;
  final String subtitle;
}

/// Represents a reference card from the NCERT / 10-Year PYQ Knowledge Bank.
@immutable
class KnowledgeItem {
  const KnowledgeItem({
    required this.content,
    required this.subject,
    required this.exam,
    required this.topic,
    required this.source,
    this.score,
  });

  final String content;
  final String subject;
  final String exam;
  final String topic;
  final String source;
  final double? score;

  factory KnowledgeItem.fromJson(Map<String, dynamic> json) {
    final meta = (json['metadata'] as Map<String, dynamic>?) ?? const {};
    return KnowledgeItem(
      content: (json['content'] as String?) ?? '',
      subject: (meta['subject'] as String?) ?? 'General',
      exam: (meta['exam'] as String?) ?? 'JEE_MAIN',
      topic: (meta['topic'] as String?) ?? 'Concept Note',
      source: (meta['source'] as String?) ?? 'NCERT',
      score: (json['score'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'content': content,
        'score': score,
        'metadata': {
          'subject': subject,
          'exam': exam,
          'topic': topic,
          'source': source,
        },
      };
}

/// Represents a single message inside the Socratic Tutor chat timeline.
@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.mode = TutorMode.explain,
    this.exam = ExamType.all,
    this.subject = SubjectType.all,
    this.references = const [],
    this.isError = false,
  });

  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final TutorMode mode;
  final ExamType exam;
  final SubjectType subject;
  final List<KnowledgeItem> references;
  final bool isError;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawRefs = (json['references'] as List<dynamic>?) ?? const [];
    return ChatMessage(
      id: (json['id'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
      isUser: (json['isUser'] as bool?) ?? false,
      timestamp: DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
          DateTime.now(),
      mode: TutorMode.values.firstWhere(
        (m) => m.apiValue == json['mode'],
        orElse: () => TutorMode.explain,
      ),
      exam: ExamType.fromApi(json['exam'] as String?),
      subject: SubjectType.fromApi(json['subject'] as String?),
      references: rawRefs
          .whereType<Map<String, dynamic>>()
          .map(KnowledgeItem.fromJson)
          .toList(),
      isError: (json['isError'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'timestamp': timestamp.toIso8601String(),
        'mode': mode.apiValue,
        'exam': exam.apiValue,
        'subject': subject.apiValue,
        'references': references.map((r) => r.toJson()).toList(),
        'isError': isError,
      };
}

/// Backend health metadata returned by `GET /api/health`.
@immutable
class BackendHealth {
  const BackendHealth({
    required this.status,
    required this.service,
    required this.hasGroqKey,
    required this.hasGoogleKey,
  });

  final String status;
  final String service;
  final bool hasGroqKey;
  final bool hasGoogleKey;

  bool get isHealthy => status == 'ok';
  bool get hasAiEngine => hasGroqKey || hasGoogleKey;

  factory BackendHealth.fromJson(Map<String, dynamic> json) {
    return BackendHealth(
      status: (json['status'] as String?) ?? 'unknown',
      service: (json['service'] as String?) ?? 'ermanower-jee-bot',
      hasGroqKey: (json['has_groq_key'] as bool?) ?? false,
      hasGoogleKey: (json['has_google_key'] as bool?) ?? false,
    );
  }
}

/// Chat response payload from `POST /api/chat`.
@immutable
class ChatApiResult {
  const ChatApiResult({
    required this.reply,
    required this.mode,
    required this.references,
  });

  final String reply;
  final String mode;
  final List<KnowledgeItem> references;

  factory ChatApiResult.fromJson(Map<String, dynamic> json) {
    final rawRefs = (json['references'] as List<dynamic>?) ?? const [];
    return ChatApiResult(
      reply: (json['reply'] as String?) ?? '',
      mode: (json['mode'] as String?) ?? 'explain',
      references: rawRefs
          .whereType<Map<String, dynamic>>()
          .map(KnowledgeItem.fromJson)
          .toList(),
    );
  }
}

/// Difficulty tiers matching the backend 3-tier adaptive QUIZ_BANK.
enum QuizTier {
  all(null, 'All Levels'),
  level1(1, 'L1: EAPCET / IPE'),
  level2(2, 'L2: JEE Main'),
  level3(3, 'L3: JEE Advanced');

  const QuizTier(this.value, this.label);
  final int? value;
  final String label;
}

/// A single multiple-choice practice question.
@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.tier,
    required this.level,
    required this.subject,
    required this.title,
    required this.question,
    required this.options,
    required this.correct,
    required this.hint,
    required this.explanation,
  });

  final String id;
  final int tier;
  final String level;
  final String subject;
  final String title;
  final String question;
  final Map<String, String> options;
  final String correct;
  final String hint;
  final String explanation;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOpts = (json['options'] as Map<String, dynamic>?) ?? const {};
    return QuizQuestion(
      id: (json['id'] as String?) ?? '',
      tier: (json['tier'] as int?) ?? 1,
      level: (json['level'] as String?) ?? 'Level 1',
      subject: (json['subject'] as String?) ?? 'General',
      title: (json['title'] as String?) ?? 'Practice Question',
      question: (json['question'] as String?) ?? '',
      options: rawOpts.map((k, v) => MapEntry(k, v.toString())),
      correct: (json['correct'] as String?) ?? 'A',
      hint: (json['hint'] as String?) ?? '',
      explanation: (json['explanation'] as String?) ?? '',
    );
  }
}

/// Persisted student accuracy and streak metrics.
@immutable
class QuizStats {
  const QuizStats({
    this.attempted = 0,
    this.correct = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
  });

  final int attempted;
  final int correct;
  final int currentStreak;
  final int bestStreak;

  double get accuracyPercent =>
      attempted == 0 ? 0.0 : (correct / attempted) * 100.0;

  QuizStats recordAnswer({required bool isCorrect}) {
    final nextStreak = isCorrect ? currentStreak + 1 : 0;
    return QuizStats(
      attempted: attempted + 1,
      correct: isCorrect ? correct + 1 : correct,
      currentStreak: nextStreak,
      bestStreak: nextStreak > bestStreak ? nextStreak : bestStreak,
    );
  }

  factory QuizStats.fromJson(Map<String, dynamic> json) {
    return QuizStats(
      attempted: (json['attempted'] as int?) ?? 0,
      correct: (json['correct'] as int?) ?? 0,
      currentStreak: (json['currentStreak'] as int?) ?? 0,
      bestStreak: (json['bestStreak'] as int?) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'attempted': attempted,
        'correct': correct,
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
      };
}

/// OCR extraction payload returned by `POST /api/ocr`.
@immutable
class OcrResult {
  const OcrResult({
    required this.rawText,
    required this.equationsLatex,
    required this.questionSummary,
    required this.formattedPrompt,
    this.detectedSubject,
    this.detectedExam,
  });

  final String rawText;
  final List<String> equationsLatex;
  final String questionSummary;
  final String formattedPrompt;
  final String? detectedSubject;
  final String? detectedExam;

  factory OcrResult.fromJson(Map<String, dynamic> json) {
    final rawEq = (json['equations_latex'] as List<dynamic>?) ?? const [];
    return OcrResult(
      rawText: (json['raw_text'] as String?) ?? '',
      equationsLatex: rawEq.map((e) => e.toString()).toList(),
      questionSummary: (json['question_summary'] as String?) ?? '',
      formattedPrompt: (json['formatted_prompt'] as String?) ?? '',
      detectedSubject: json['detected_subject'] as String?,
      detectedExam: json['detected_exam'] as String?,
    );
  }
}


