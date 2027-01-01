import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/ai_summary_provider.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';

// Owner: Elshod. Shown at the top of the Today feed.

/// A "Summarize today" button. Once tapped, a card with the AI summary, a
/// spinner while it loads, or an error with Retry.
class AiSummaryCard extends ConsumerWidget {
  const AiSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(aiSummaryProvider);
    final notifier = ref.read(aiSummaryProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    // Not asked for yet: only the button.
    if (summary case AsyncData(value: null)) {
      return Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          onPressed: notifier.summarize,
          icon: Icon(Icons.auto_awesome, color: context.colors.primary),
          label: const Text('Summarize today'),
        ),
      );
    }

    final Widget content = switch (summary) {
      AsyncData(value: '') => Text(
        'Nothing changed today',
        style: textTheme.bodyLarge?.copyWith(color: context.colors.textMuted),
      ),
      AsyncData(:final value?) => Text(value, style: textTheme.bodyLarge),
      AsyncError(:final error) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error is AiException
                ? error.message
                : "Couldn't reach the AI service. Check your connection.",
            style: textTheme.bodyLarge?.copyWith(
              color: context.colors.cancelled,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: notifier.summarize,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
      _ => const Row(
        children: [
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 12),
          Text('Summarizing…'),
        ],
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 8),
                Text('AI SUMMARY', style: textTheme.labelMedium),
              ],
            ),
            const SizedBox(height: 10),
            content,
            if (summary case AsyncData(value: final text?)
                when text.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                'Written by AI from the updates below. Check them for details.',
                style: textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
