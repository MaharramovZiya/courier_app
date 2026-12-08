import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../shared/components/confirm_dialog.dart';
import '../../../../shared/components/state_views.dart';
import '../../../settings/presentation/providers/locale_provider.dart';
import '../../../settings/presentation/providers/theme_provider.dart';
import '../../domain/entities/delivery_order.dart';
import '../mappers/delivery_ui_mapper.dart';
import '../providers/delivery_provider.dart';
import '../widgets/delivery_card.dart';
import '../widgets/delivery_filter_bar.dart';
import '../widgets/new_delivery_sheet.dart';
import '../widgets/summary_cards.dart';
import '../widgets/summary_report_sheet.dart';
import 'delivery_detail_screen.dart';

enum _HomeMenuAction { resetDemo, simulateError }

/// Main dashboard screen composing summary KPIs, filters, and delivery feed.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnackBar(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _clearSearchAndFilters(DeliveryProvider provider) {
    _searchController.clear();
    provider.clearFilters();
  }

  Future<void> _openSummarySheet(
    BuildContext context,
    DeliveryProvider provider,
  ) async {
    final result = await showModalBottomSheet<SummarySheetResult?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SummaryReportSheet(summary: provider.summary),
    );

    if (!context.mounted || result == null) return;
    final l10n = AppLocalizations.of(context);

    if (result.exportedLabel != null) {
      _showSnackBar(context, l10n.copiedToClipboard(result.exportedLabel!));
    } else if (result.importedCount != null) {
      _searchController.clear();
      _showSnackBar(context, l10n.importedOrdersCount(result.importedCount!));
    }
  }

  Future<void> _handleQuickAdvance(
    BuildContext context,
    DeliveryProvider provider,
    DeliveryOrder order,
  ) async {
    final nextStatus = order.status.nextStatus;
    if (nextStatus == null) return;

    final updated = await provider.advanceOrderStatus(order.id);
    if (!context.mounted) return;

    final l10n = AppLocalizations.of(context);
    _showSnackBar(
      context,
      updated
          ? l10n.orderMovedTo(
              order.trackingCode,
              DeliveryUiMapper.statusLabel(nextStatus, l10n),
            )
          : l10n.statusUpdateFailed,
    );
  }

  Future<void> _openNewDeliverySheet(BuildContext context) async {
    final created = await showModalBottomSheet<DeliveryOrder?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const NewDeliverySheet(),
    );

    if (!context.mounted || created == null) return;
    _showSnackBar(
      context,
      AppLocalizations.of(context).createdDelivery(created.trackingCode),
    );
  }

  Future<void> _confirmResetDemoData(
    BuildContext context,
    DeliveryProvider provider,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.resetDemoTitle,
      message: l10n.resetDemoBody,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.reset,
    );

    if (!confirmed || !context.mounted) return;

    _searchController.clear();
    final resetOk = await provider.resetDemoData();
    if (!context.mounted) return;
    _showSnackBar(context, resetOk ? l10n.demoRestored : l10n.demoResetFailed);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeliveryProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(
                Icons.local_shipping_rounded,
                size: 18,
                color: scheme.onPrimary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          Semantics(
            button: true,
            label: l10n.switchLanguageTooltip,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: TextButton(
                onPressed: () => localeProvider.toggleLocale(),
                style: TextButton.styleFrom(
                  backgroundColor: scheme.surfaceContainerLowest,
                  foregroundColor: scheme.onSurface,
                  side: BorderSide(color: scheme.outlineVariant),
                  shape: const StadiumBorder(),
                  minimumSize: const Size(36, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.languageCodeLabel,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.operationalSummary,
            visualDensity: VisualDensity.compact,
            onPressed: provider.viewState == DeliveryViewState.loaded
                ? () => _openSummarySheet(context, provider)
                : null,
            icon: const Icon(Icons.analytics_outlined),
          ),
          IconButton(
            tooltip: '${themeProvider.themeModeLabel} (tap to switch)',
            visualDensity: VisualDensity.compact,
            onPressed: () => themeProvider.cycleThemeMode(),
            icon: Icon(themeProvider.themeModeIcon),
          ),
          IconButton(
            tooltip: l10n.refresh,
            visualDensity: VisualDensity.compact,
            onPressed: provider.viewState == DeliveryViewState.loading
                ? null
                : () => provider.loadOrders(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          PopupMenuButton<_HomeMenuAction>(
            tooltip: l10n.moreOptions,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            onSelected: (action) {
              switch (action) {
                case _HomeMenuAction.resetDemo:
                  _confirmResetDemoData(context, provider);
                case _HomeMenuAction.simulateError:
                  provider.loadOrders(forceError: true);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<_HomeMenuAction>(
                value: _HomeMenuAction.resetDemo,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.restore_rounded, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.resetDemoData,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<_HomeMenuAction>(
                value: _HomeMenuAction.simulateError,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off_rounded, size: 18),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.simulateNetworkError,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: provider.viewState == DeliveryViewState.loaded
          ? FloatingActionButton.extended(
              onPressed: () => _openNewDeliverySheet(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.newDelivery),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: _buildBody(context, provider, l10n),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    DeliveryProvider provider,
    AppLocalizations l10n,
  ) {
    switch (provider.viewState) {
      case DeliveryViewState.initial:
      case DeliveryViewState.loading:
        return const LoadingView();
      case DeliveryViewState.error:
        return ErrorView(
          message: provider.errorMessage ?? l10n.somethingWentWrong,
          onRetry: () => provider.loadOrders(),
        );
      case DeliveryViewState.loaded:
        final orders = provider.filteredOrders;

        return RefreshIndicator(
          onRefresh: provider.refreshOrders,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SummaryCards(
                        totalCount: provider.totalCount,
                        activeCount: provider.activeCount,
                        deliveredCount: provider.deliveredCount,
                      ),
                      const SizedBox(height: 16),
                      DeliveryFilterBar(
                        searchController: _searchController,
                        searchQuery: provider.searchQuery,
                        selectedFilter: provider.selectedFilter,
                        sortOption: provider.sortOption,
                        onSearchChanged: provider.setSearchQuery,
                        onClearSearch: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                        onFilterSelected: provider.setFilter,
                        onSortSelected: provider.setSortOption,
                      ),
                    ],
                  ),
                ),
              ),
              if (orders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyView(
                    title: provider.hasActiveFilters
                        ? l10n.noMatchingDeliveries
                        : l10n.noDeliveriesYet,
                    subtitle: provider.hasActiveFilters
                        ? l10n.adjustFiltersSubtitle
                        : l10n.createFirstOrderSubtitle,
                    actionLabel: provider.hasActiveFilters
                        ? l10n.clearFilters
                        : null,
                    onAction: provider.hasActiveFilters
                        ? () => _clearSearchAndFilters(provider)
                        : null,
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  sliver: SliverList.separated(
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return DeliveryCard(
                        order: order,
                        isUpdating: provider.isUpdating,
                        onQuickAdvance: order.status.nextStatus != null
                            ? () =>
                                  _handleQuickAdvance(context, provider, order)
                            : null,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  DeliveryDetailScreen(orderId: order.id),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        );
    }
  }
}
