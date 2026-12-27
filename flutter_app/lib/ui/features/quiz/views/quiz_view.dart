import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/tutor_models.dart';
import '../view_models/quiz_view_model.dart';

/// Interactive 3-tier adaptive quiz screen with live accuracy & streak banner.
class QuizView extends StatelessWidget {
  const QuizView({super.key, required this.viewModel});

  final QuizViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final question = viewModel.currentQuestion;
        final stats = viewModel.stats;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Adaptive Quiz & Streak',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            actions: [
              if (viewModel.isOffline)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(Icons.offline_bolt_outlined, size: 16),
                    label: Text('Offline'),
                  ),
                ),
              if (stats.attempted > 0)
                IconButton(
                  tooltip: 'Reset streak & accuracy',
                  icon: const Icon(Icons.restart_alt_rounded),
                  onPressed: viewModel.resetStats,
                ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _StatsBanner(stats: stats),
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: QuizTier.values.map((tier) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(tier.label),
                            selected: viewModel.selectedTier == tier,
                            onSelected: (_) => viewModel.selectTier(tier),
                            visualDensity: VisualDensity.compact,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        SubjectType.all,
                        SubjectType.physics,
                        SubjectType.maths,
                        SubjectType.chemistry,
                      ].map((subject) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(subject.label),
                            selected: viewModel.selectedSubject == subject,
                            onSelected: (_) => viewModel.selectSubject(subject),
                            visualDensity: VisualDensity.compact,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (viewModel.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (question == null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No questions matched those filters. Try selecting '
                          '"All Levels" or another subject.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  else
                    _QuestionCard(
                      question: question,
                      questionNumber: viewModel.currentIndex + 1,
                      totalQuestions: viewModel.questions.length,
                      selectedOption: viewModel.selectedOption,
                      showHint: viewModel.showHint,
                      onSelectOption: viewModel.submitAnswer,
                      onToggleHint: viewModel.toggleHint,
                      onNext: viewModel.nextQuestion,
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

class _StatsBanner extends StatelessWidget {
  const _StatsBanner({required this.stats});

  final QuizStats stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.primaryContainer.withValues(alpha: 0.55),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Wrap(
          alignment: WrapAlignment.spaceAround,
          spacing: 16,
          runSpacing: 10,
          children: [
            _StatTile(
              icon: Icons.local_fire_department_rounded,
              label: 'Streak',
              value: '${stats.currentStreak}',
              highlightColor: scheme.primary,
            ),
            _StatTile(
              icon: Icons.emoji_events_outlined,
              label: 'Best',
              value: '${stats.bestStreak}',
              highlightColor: scheme.onPrimaryContainer,
            ),
            _StatTile(
              icon: Icons.track_changes_rounded,
              label: 'Accuracy',
              value: '${stats.accuracyPercent.toStringAsFixed(0)}%',
              highlightColor: scheme.onPrimaryContainer,
            ),
            _StatTile(
              icon: Icons.check_circle_outline_rounded,
              label: 'Solved',
              value: '${stats.correct}/${stats.attempted}',
              highlightColor: scheme.onPrimaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.highlightColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: highlightColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.questionNumber,
    required this.totalQuestions,
    required this.selectedOption,
    required this.showHint,
    required this.onSelectOption,
    required this.onToggleHint,
    required this.onNext,
  });

  final QuizQuestion question;
  final int questionNumber;
  final int totalQuestions;
  final String? selectedOption;
  final bool showHint;
  final ValueChanged<String> onSelectOption;
  final VoidCallback onToggleHint;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final answered = selectedOption != null;
    final isCorrect = selectedOption == question.correct;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text(question.subject),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    question.level,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '$questionNumber / $totalQuestions',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              question.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            SelectableText(
              question.question,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 16),
            ...question.options.entries.map((entry) {
              final key = entry.key;
              final label = entry.value;
              final isThisSelected = selectedOption == key;
              final isThisCorrect = key == question.correct;

              Color borderColor = scheme.outlineVariant;
              Color bgColor = scheme.surface;
              IconData? trailingIcon;

              if (answered) {
                if (isThisCorrect) {
                  borderColor = Colors.green;
                  bgColor = Colors.green.withValues(alpha: 0.12);
                  trailingIcon = Icons.check_circle_rounded;
                } else if (isThisSelected) {
                  borderColor = scheme.error;
                  bgColor = scheme.errorContainer.withValues(alpha: 0.6);
                  trailingIcon = Icons.cancel_rounded;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: answered ? null : () => onSelectOption(key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: borderColor,
                        width: (answered && (isThisCorrect || isThisSelected))
                            ? 1.8
                            : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: scheme.surfaceContainerHighest,
                          child: Text(
                            key,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (trailingIcon != null)
                          Icon(
                            trailingIcon,
                            size: 20,
                            color: isThisCorrect ? Colors.green : scheme.error,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onToggleHint,
                  icon: Icon(
                    showHint ? Icons.visibility_off : Icons.lightbulb_outline,
                  ),
                  label: Text(showHint ? 'Hide Hint' : 'Show Hint'),
                ),
                if (answered)
                  FilledButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Next Question'),
                  ),
              ],
            ),
            if (showHint) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Hint: ${question.hint}',
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
              ),
            ],
            if (answered) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isCorrect
                      ? Colors.green.withValues(alpha: 0.1)
                      : scheme.errorContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCorrect
                          ? 'Correct! Keep the streak going.'
                          : 'Not quite — Correct answer: ${question.correct}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SelectableText(
                      question.explanation,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
