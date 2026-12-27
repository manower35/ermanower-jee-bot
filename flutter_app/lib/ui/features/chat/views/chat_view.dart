import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/tutor_models.dart';
import '../view_models/chat_view_model.dart';

/// Adaptive Socratic AI Tutor chat screen for both mobile and desktop windows.
class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.viewModel});

  final ChatViewModel viewModel;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<({String label, String prompt, TutorMode mode})> _starters = [
    (
      label: 'Quadratic Equations Formula Card',
      prompt: 'Quadratic equations, discriminant, and location of roots',
      mode: TutorMode.formula,
    ),
    (
      label: 'SN1 vs SN2 Reaction Traps',
      prompt: 'SN1 vs SN2 mechanisms in Organic Chemistry',
      mode: TutorMode.compare,
    ),
    (
      label: 'Newton’s Laws Speed Trick',
      prompt: 'Pulley and wedge constraint problems in Laws of Motion',
      mode: TutorMode.trick,
    ),
    (
      label: 'Electrostatics Common Mistakes',
      prompt: 'Gauss law and electric potential inside spheres',
      mode: TutorMode.mistakes,
    ),
  ];

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSend([String? overrideText]) async {
    final text = overrideText ?? _inputController.text;
    if (text.trim().isEmpty) return;
    if (overrideText == null) {
      _inputController.clear();
    }
    await widget.viewModel.sendMessage(text);
    _scrollToBottom();
  }

  Future<void> _handlePickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1800,
      imageQuality: 85,
    );
    if (file == null) return;

    final bytes = await file.readAsBytes();
    final lowerName = file.name.toLowerCase();
    final mimeType = lowerName.endsWith('.png')
        ? 'image/png'
        : lowerName.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';

    final caption = _inputController.text.trim();
    if (caption.isNotEmpty) {
      _inputController.clear();
    }

    await widget.viewModel.sendImageDoubt(
      imageBytes: bytes,
      fileName: file.name,
      mimeType: mimeType,
      caption: caption,
    );
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final messages = vm.messages;

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ErManower AI Tutor',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                ),
                Text(
                  'IIT-JEE • TG EAPCET • IPE Board',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
                ),
              ],
            ),
            actions: [
              if (messages.isNotEmpty)
                IconButton(
                  tooltip: 'Clear chat',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: vm.clearHistory,
                ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                children: [
                  _FilterBar(viewModel: vm),
                  const Divider(height: 1),
                  Expanded(
                    child: messages.isEmpty
                        ? _EmptyState(
                            onSelectStarter: (starter) {
                              vm.selectMode(starter.mode);
                              _handleSend(starter.prompt);
                            },
                            starters: _starters,
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            itemCount: messages.length + (vm.isSending ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == messages.length) {
                                return const _TypingIndicator();
                              }
                              return _MessageBubble(message: messages[index]);
                            },
                          ),
                  ),
                  const Divider(height: 1),
                  Container(
                    color: colorScheme.surface,
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          IconButton(
                            tooltip: 'Upload question photo (OCR)',
                            onPressed: vm.isSending ? null : _handlePickImage,
                            icon: const Icon(
                              Icons.add_photo_alternate_outlined,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: TextField(
                              controller: _inputController,
                              minLines: 1,
                              maxLines: 5,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _handleSend(),
                              decoration: InputDecoration(
                                hintText:
                                    'Ask a ${vm.selectedMode.label.toLowerCase()} question…',
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilledButton(
                            onPressed: vm.isSending ? null : _handleSend,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(52, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: vm.isSending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded),
                          ),
                        ],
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

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.viewModel});

  final ChatViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TutorMode.values.map((mode) {
                final selected = viewModel.selectedMode == mode;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(mode.label),
                    selected: selected,
                    onSelected: (_) => viewModel.selectMode(mode),
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _CompactDropdown<ExamType>(
                label: 'Exam',
                value: viewModel.selectedExam,
                items: ExamType.values,
                itemLabel: (e) => e.label,
                onChanged: (value) {
                  if (value != null) viewModel.selectExam(value);
                },
              ),
              _CompactDropdown<SubjectType>(
                label: 'Subject',
                value: viewModel.selectedSubject,
                items: SubjectType.values,
                itemLabel: (s) => s.label,
                onChanged: (value) {
                  if (value != null) viewModel.selectSubject(value);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompactDropdown<T> extends StatelessWidget {
  const _CompactDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isDense: true,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text('$label: ${itemLabel(item)}'),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.starters,
    required this.onSelectStarter,
  });

  final List<({String label, String prompt, TutorMode mode})> starters;
  final void Function(({String label, String prompt, TutorMode mode}))
      onSelectStarter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          CircleAvatar(
            radius: 30,
            backgroundColor: scheme.primaryContainer,
            child: Icon(
              Icons.school_rounded,
              size: 30,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Your Socratic JEE & EAPCET Mentor',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Pick a mode above (Explain, Formula, Speed Trick, Traps, Proof) '
            'and ask any Maths, Physics, Chemistry, or Biology question.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final useTwoColumns = constraints.maxWidth >= 560;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: starters.map((starter) {
                  final width = useTwoColumns
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return SizedBox(
                    width: width,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onSelectStarter(starter),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                starter.mode.label.toUpperCase(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                starter.label,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                starter.prompt,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUser = message.isUser;

    final bgColor = message.isError
        ? scheme.errorContainer
        : isUser
            ? scheme.primaryContainer
            : scheme.surfaceContainerHigh;
    final fgColor = message.isError
        ? scheme.onErrorContainer
        : isUser
            ? scheme.onPrimaryContainer
            : scheme.onSurface;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isUser ? 16 : 4),
              bottomRight: Radius.circular(isUser ? 4 : 16),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isUser
                        ? Icons.person_outline
                        : message.isError
                            ? Icons.error_outline
                            : Icons.auto_awesome,
                    size: 14,
                    color: fgColor.withValues(alpha: 0.75),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isUser ? 'You' : 'ErManower (${message.mode.label})',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: fgColor.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (!isUser) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: message.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Response copied to clipboard'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: Icon(
                          Icons.copy_rounded,
                          size: 14,
                          color: fgColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              SelectableText(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: fgColor,
                  height: 1.45,
                ),
              ),
              if (message.references.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: message.references
                      .map(
                        (ref) => Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: const Icon(Icons.menu_book_outlined, size: 14),
                          label: Text(
                            ref.topic,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  const _TypingIndicator();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('Thinking through the Socratic steps…'),
          ],
        ),
      ),
    );
  }
}
