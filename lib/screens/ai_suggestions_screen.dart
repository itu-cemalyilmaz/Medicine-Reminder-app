import 'package:flutter/material.dart';
import 'package:medicine_reminder/features/ai/ai_suggestion.dart';
import 'package:medicine_reminder/features/ai/ai_suggestion_service.dart';
import 'package:medicine_reminder/l10n/app_localizations.dart';
import 'package:medicine_reminder/models/models.dart';

class AiSuggestionsScreen extends StatelessWidget {
  const AiSuggestionsScreen({super.key, required this.medicines});

  final List<Medicine> medicines;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.aiSuggestionsTitle),
      ),
      body: medicines.isEmpty
          ? _EmptyState(message: loc.aiSuggestionsEmptyState)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: medicines.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _AiSuggestionItem(
                medicine: medicines[index],
                loc: loc,
              ),
            ),
    );
  }
}

class _AiSuggestionItem extends StatefulWidget {
  const _AiSuggestionItem({
    required this.medicine,
    required this.loc,
  });

  final Medicine medicine;
  final AppLocalizations loc;

  @override
  State<_AiSuggestionItem> createState() => _AiSuggestionItemState();
}

class _AiSuggestionItemState extends State<_AiSuggestionItem> {
  final AiSuggestionService _service = AiSuggestionService();
  late Future<AiSuggestion> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = _service.getSuggestion(widget.medicine);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AiSuggestion>(
      future: _future,
      builder: (context, snapshot) {
        final suggestion = snapshot.data ??
            AiSuggestion.placeholder(widget.medicine);
        
        return _AiSuggestionCard(
          suggestion: suggestion,
          isLoading: snapshot.connectionState == ConnectionState.waiting,
          hasError: snapshot.hasError,
          loc: widget.loc,
          onRetry: () {
            setState(() {
              _load();
            });
          },
        );
      },
    );
  }
}

class _AiSuggestionCard extends StatelessWidget {
  const _AiSuggestionCard({
    required this.suggestion,
    required this.isLoading,
    required this.hasError,
    required this.loc,
    required this.onRetry,
  });

  final AiSuggestion suggestion;
  final bool isLoading;
  final bool hasError;
  final AppLocalizations loc;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sentences = suggestion.hasContent ? suggestion.sentences! : const [];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _opacity(theme.colorScheme.surface, .4),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      suggestion.medicine.name,
                      style: theme.textTheme.titleMedium!
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (hasError)
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: onRetry,
                  tooltip: loc.aiSuggestionsRetry,
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (hasError)
            Text(
              loc.aiSuggestionsError,
              style: theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.error),
            )
          else if (sentences.isEmpty && !isLoading)
            Text(
              loc.aiSuggestionsNoInfo,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.hintColor,
                fontStyle: FontStyle.italic,
              ),
            )
          else if (sentences.isNotEmpty)
            ...sentences.map(
              (sentence) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  sentence,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}

Color _opacity(Color color, double opacity) {
  final clamped = opacity.clamp(0.0, 1.0);
  return color.withAlpha((clamped * 255).round());
}
