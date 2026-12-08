import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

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

    return Card(
      elevation: 0,
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.deliveryNotes,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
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
                    icon: Icon(
                      hasNotes ? Icons.edit_outlined : Icons.add_rounded,
                      size: 18,
                    ),
                    label: Text(hasNotes ? l10n.edit : l10n.addNote),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              hasNotes ? notes! : l10n.noNotesPlaceholder,
              style: textTheme.bodyMedium?.copyWith(
                color: hasNotes ? scheme.onSurface : scheme.onSurfaceVariant,
                fontStyle: hasNotes ? FontStyle.normal : FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
