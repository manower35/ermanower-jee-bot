import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/tutor_models.dart';

/// Persists user preferences and local chat history across sessions.
class LocalStorageService {
  static const String _keyBaseUrl = 'api_base_url';
  static const String _keyThemeMode = 'theme_mode';
  static const String _keyChatHistory = 'chat_history_v1';

  /// Default API URL points to the local FastAPI server.
  /// On Android emulators, users can switch to `http://10.0.2.2:8000`
  /// or their deployed Render / Cloud URL inside Settings.
  static const String defaultBaseUrl = 'http://localhost:8000';

  Future<String> loadBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl) ?? defaultBaseUrl;
  }

  Future<void> saveBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, url.trim());
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyThemeMode);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString(_keyThemeMode, raw);
  }

  Future<List<ChatMessage>> loadChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyChatHistory);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveChatHistory(List<ChatMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString(_keyChatHistory, encoded);
  }

  Future<void> clearChatHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyChatHistory);
  }

  static const String _keyQuizStats = 'quiz_stats_v1';

  Future<QuizStats> loadQuizStats() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyQuizStats);
    if (raw == null || raw.isEmpty) return const QuizStats();
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return QuizStats.fromJson(decoded);
    } catch (_) {
      return const QuizStats();
    }
  }

  Future<void> saveQuizStats(QuizStats stats) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyQuizStats, jsonEncode(stats.toJson()));
  }

  Future<void> resetQuizStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyQuizStats);
  }
}
