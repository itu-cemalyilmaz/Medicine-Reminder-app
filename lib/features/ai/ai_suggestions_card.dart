import 'package:flutter/material.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:medicine_reminder/models/models.dart';
import 'package:medicine_reminder/screens/ai_suggestions_screen.dart';

class AiSuggestionsCard extends StatelessWidget {
  const AiSuggestionsCard({super.key, required this.medicines});

  final List<Medicine> medicines;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  loc.aiSuggestionsTitle,
                  style: theme.textTheme.titleMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              loc.aiSuggestionsPreview,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AiSuggestionsScreen(medicines: medicines),
                    ),
                  );
                },
                child: Text(loc.aiSuggestionsViewButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
