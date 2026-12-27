import 'package:material_ui/material_ui.dart';

import 'data/repositories/tutor_repository.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/tutor_api_service.dart';
import 'ui/core/adaptive_shell.dart';
import 'ui/core/app_theme.dart';
import 'ui/features/chat/view_models/chat_view_model.dart';
import 'ui/features/knowledge/view_models/knowledge_view_model.dart';
import 'ui/features/quiz/view_models/quiz_view_model.dart';
import 'ui/features/settings/view_models/settings_view_model.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = TutorRepository(
    apiService: TutorApiService(),
    storageService: LocalStorageService(),
  );

  runApp(ErManowerApp(repository: repository));
}

class ErManowerApp extends StatefulWidget {
  const ErManowerApp({super.key, required this.repository});

  final TutorRepository repository;

  @override
  State<ErManowerApp> createState() => _ErManowerAppState();
}

class _ErManowerAppState extends State<ErManowerApp> {
  late final ChatViewModel _chatViewModel;
  late final KnowledgeViewModel _knowledgeViewModel;
  late final QuizViewModel _quizViewModel;
  late final SettingsViewModel _settingsViewModel;

  @override
  void initState() {
    super.initState();
    _chatViewModel = ChatViewModel(repository: widget.repository)
      ..loadHistory();
    _knowledgeViewModel = KnowledgeViewModel(repository: widget.repository)
      ..loadItems();
    _quizViewModel = QuizViewModel(repository: widget.repository)..init();
    _settingsViewModel = SettingsViewModel(repository: widget.repository)
      ..loadSettings();
  }

  @override
  void dispose() {
    _chatViewModel.dispose();
    _knowledgeViewModel.dispose();
    _quizViewModel.dispose();
    _settingsViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settingsViewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'ErManower JEE Tutor',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _settingsViewModel.themeMode,
          home: AdaptiveShell(
            chatViewModel: _chatViewModel,
            knowledgeViewModel: _knowledgeViewModel,
            quizViewModel: _quizViewModel,
            settingsViewModel: _settingsViewModel,
          ),
        );
      },
    );
  }
}
