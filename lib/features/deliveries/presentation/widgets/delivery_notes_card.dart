import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/components/app_card.dart';

/// Displays special delivery instructions in a soft callout box with Edit/Add action.
class DeliveryNotesCard extends StatelessWidget {
  const DeliveryNotesCard({
    super.key,
    required this.notes,
    required this.isUpdating,
    required this.onEditNotes,
  });

  final String? notes;
  final bool isUpdating;
  final VoidCallback onEditNotes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final hasNotes = notes != null && notes!.trim().isNotEmpty;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: scheme.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.sticky_note_2_rounded,
                        size: 17,
                        color: scheme.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.deliveryNotes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: hasNotes ? l10n.edit : l10n.addNote,
                child: TextButton.icon(
                  onPressed: isUpdating ? null : onEditNotes,
                  style: TextButton.styleFrom(
                    backgroundColor: scheme.surfaceContainerLow,
                    foregroundColor: scheme.onSurface,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: Icon(
                    hasNotes ? Icons.edit_rounded : Icons.add_rounded,
                    size: 16,
                  ),
                  label: Text(hasNotes ? l10n.edit : l10n.addNote),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              hasNotes ? notes! : l10n.noNotesPlaceholder,
              style: textTheme.bodyMedium?.copyWith(
                color: hasNotes ? scheme.onSurface : scheme.onSurfaceVariant,
                fontStyle: hasNotes ? FontStyle.normal : FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
