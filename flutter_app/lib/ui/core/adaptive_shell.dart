import 'package:material_ui/material_ui.dart';

import '../features/chat/view_models/chat_view_model.dart';
import '../features/chat/views/chat_view.dart';
import '../features/knowledge/view_models/knowledge_view_model.dart';
import '../features/knowledge/views/knowledge_view.dart';
import '../features/quiz/view_models/quiz_view_model.dart';
import '../features/quiz/views/quiz_view.dart';
import '../features/settings/view_models/settings_view_model.dart';
import '../features/settings/views/settings_view.dart';

/// Adaptive navigation shell:
/// - Desktop / PC / wide tablets (>= 720px): persistent `NavigationRail`
/// - Mobile / narrow windows (< 720px): bottom `NavigationBar`
class AdaptiveShell extends StatefulWidget {
  const AdaptiveShell({
    super.key,
    required this.chatViewModel,
    required this.knowledgeViewModel,
    required this.quizViewModel,
    required this.settingsViewModel,
  });

  final ChatViewModel chatViewModel;
  final KnowledgeViewModel knowledgeViewModel;
  final QuizViewModel quizViewModel;
  final SettingsViewModel settingsViewModel;

  @override
  State<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends State<AdaptiveShell> {
  static const double _desktopBreakpoint = 720;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ChatView(viewModel: widget.chatViewModel),
      QuizView(viewModel: widget.quizViewModel),
      KnowledgeView(viewModel: widget.knowledgeViewModel),
      SettingsView(
        viewModel: widget.settingsViewModel,
        onClearChat: widget.chatViewModel.clearHistory,
      ),
    ];

    const destinations = [
      (
        icon: Icons.chat_bubble_outline_rounded,
        selectedIcon: Icons.chat_bubble_rounded,
        label: 'Tutor',
      ),
      (
        icon: Icons.quiz_outlined,
        selectedIcon: Icons.quiz_rounded,
        label: 'Quiz',
      ),
      (
        icon: Icons.menu_book_outlined,
        selectedIcon: Icons.menu_book_rounded,
        label: 'Formulas',
      ),
      (
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        label: 'Settings',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= _desktopBreakpoint;
        if (isDesktop) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (index) {
                    setState(() => _selectedIndex = index);
                  },
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Icon(
                      Icons.school_rounded,
                      size: 30,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  destinations: destinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: pages,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: pages,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: destinations
                .map(
                  (d) => NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }
}
