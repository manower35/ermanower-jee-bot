import 'package:material_ui/material_ui.dart';

import '../../../../data/repositories/tutor_repository.dart';
import '../../../../domain/models/tutor_models.dart';

/// Manages backend server configuration, connection checks, and theme mode.
class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel({required this._repository});

  final TutorRepository _repository;

  String _baseUrl = 'http://localhost:8000';
  String get baseUrl => _baseUrl;

  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  bool _isChecking = false;
  bool get isChecking => _isChecking;

  BackendHealth? _health;
  BackendHealth? get health => _health;

  String? _statusMessage;
  String? get statusMessage => _statusMessage;

  Future<void> loadSettings() async {
    _baseUrl = await _repository.getBaseUrl();
    _themeMode = await _repository.getThemeMode();
    notifyListeners();
  }

  Future<void> saveBaseUrl(String newUrl) async {
    final cleaned = newUrl.trim();
    if (cleaned.isEmpty) return;
    _baseUrl = cleaned;
    await _repository.setBaseUrl(cleaned);
    _statusMessage = 'Saved backend URL.';
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _repository.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> testConnection([String? urlOverride]) async {
    final target = (urlOverride ?? _baseUrl).trim();
    if (target.isEmpty) return;

    _isChecking = true;
    _statusMessage = null;
    _health = null;
    notifyListeners();

    try {
      final result = await _repository.checkHealth(target);
      _health = result;
      _baseUrl = target;
      await _repository.setBaseUrl(target);
      _statusMessage = result.hasAiEngine
          ? 'Connected — AI tutor engine is ready.'
          : 'Connected — server online, but no AI API key is configured.';
    } catch (error) {
      _health = null;
      _statusMessage =
          'Connection failed: ${error.toString().replaceFirst('Exception: ', '')}';
    } finally {
      _isChecking = false;
      notifyListeners();
    }
  }
}
