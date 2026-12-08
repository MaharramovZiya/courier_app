import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../mappers/delivery_ui_mapper.dart';
import '../providers/delivery_provider.dart';

/// Search bar, status filter chips, and sort selector for the delivery feed.
class DeliveryFilterBar extends StatelessWidget {
  const DeliveryFilterBar({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.selectedFilter,
    required this.sortOption,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFilterSelected,
    required this.onSortSelected,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final DeliveryFilter selectedFilter;
  final DeliverySortOption sortOption;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<DeliveryFilter> onFilterSelected;
  final ValueChanged<DeliverySortOption> onSortSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final currentSortLabel = DeliveryUiMapper.sortLabel(sortOption, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: searchQuery.isNotEmpty
                ? IconButton(
                    tooltip: l10n.clearSearch,
                    onPressed: onClearSearch,
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: DeliveryFilter.values.map((filter) {
                  final label = DeliveryUiMapper.filterLabel(filter, l10n);
                  return Semantics(
                    selected: selectedFilter == filter,
                    label: label,
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selectedFilter == filter,
                      onSelected: (_) => onFilterSelected(filter),
                    ),
                  );
                }).toList(),
              ),
              Semantics(
                button: true,
                label: '${l10n.sortDeliveries}: $currentSortLabel',
                child: PopupMenuButton<DeliverySortOption>(
                  tooltip: l10n.sortDeliveries,
                  initialValue: sortOption,
                  onSelected: onSortSelected,
                  itemBuilder: (context) => DeliverySortOption.values
                      .map(
                        (option) => PopupMenuItem<DeliverySortOption>(
                          value: option,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                sortOption == option
                                    ? Icons.check_rounded
                                    : Icons.sort_rounded,
                                size: 18,
                                color: sortOption == option
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  DeliveryUiMapper.sortLabel(option, l10n),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.swap_vert_rounded,
                          size: 18,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            currentSortLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
