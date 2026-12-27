import 'package:material_ui/material_ui.dart';

import '../view_models/settings_view_model.dart';

/// Settings view for backend API configuration, theme mode, and app details.
class SettingsView extends StatefulWidget {
  const SettingsView({
    super.key,
    required this.viewModel,
    required this.onClearChat,
  });

  final SettingsViewModel viewModel;
  final Future<void> Function() onClearChat;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.viewModel.baseUrl);
    widget.viewModel.addListener(_syncUrlField);
  }

  void _syncUrlField() {
    if (_urlController.text != widget.viewModel.baseUrl &&
        !widget.viewModel.isChecking) {
      _urlController.text = widget.viewModel.baseUrl;
    }
  }

  @override
  void dispose() {
    widget.viewModel.removeListener(_syncUrlField);
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Backend API Connection',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Connect to your FastAPI server (`api.py`).\n'
                            '• Desktop / Web local: http://localhost:8000\n'
                            '• Android emulator: http://10.0.2.2:8000\n'
                            '• Hosted: https://your-service.onrender.com',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _urlController,
                            keyboardType: TextInputType.url,
                            decoration: const InputDecoration(
                              labelText: 'Server Base URL',
                              hintText: 'http://localhost:8000',
                              prefixIcon: Icon(Icons.dns_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: vm.isChecking
                                    ? null
                                    : () => vm.testConnection(
                                          _urlController.text,
                                        ),
                                icon: vm.isChecking
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.wifi_tethering),
                                label: const Text('Save & Test'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    vm.saveBaseUrl(_urlController.text),
                                icon: const Icon(Icons.save_outlined),
                                label: const Text('Save Only'),
                              ),
                            ],
                          ),
                          if (vm.statusMessage != null) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  vm.health?.isHealthy == true
                                      ? Icons.check_circle_outline
                                      : Icons.info_outline,
                                  size: 18,
                                  color: vm.health?.isHealthy == true
                                      ? scheme.primary
                                      : scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    vm.statusMessage!,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Appearance',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<ThemeMode>(
                            segments: const [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text('System'),
                                icon: Icon(Icons.brightness_auto_outlined),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                label: Text('Light'),
                                icon: Icon(Icons.light_mode_outlined),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                label: Text('Dark'),
                                icon: Icon(Icons.dark_mode_outlined),
                              ),
                            ],
                            selected: {vm.themeMode},
                            onSelectionChanged: (selection) {
                              vm.setThemeMode(selection.first);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.delete_sweep_outlined),
                      title: const Text('Clear saved chat history'),
                      subtitle: const Text(
                        'Removes local messages stored on this device.',
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          await widget.onClearChat();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Chat history cleared'),
                              ),
                            );
                          }
                        },
                        child: const Text('Clear'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.school_outlined),
                      title: const Text('ErManower JEE Tutor'),
                      subtitle: const Text(
                        'Built by Manower Labs (manowerlabs.com) • Hyderabad\n'
                        'Flutter & Dart multi-platform client for Android, iOS, '
                        'Windows, macOS, Linux, and Web.',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
