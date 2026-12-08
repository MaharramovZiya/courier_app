import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/delivery_order.dart';
import '../providers/delivery_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/delivery_card.dart';
import '../widgets/delivery_filter_bar.dart';
import '../widgets/new_delivery_sheet.dart';
import '../widgets/state_views.dart';
import '../widgets/summary_cards.dart';
import '../widgets/summary_report_sheet.dart';
import 'delivery_detail_screen.dart';

enum _HomeMenuAction { resetDemo, simulateError }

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

  void _clearSearchAndFilters(DeliveryProvider provider) {
    _searchController.clear();
    provider.clearFilters();
  }

  Future<void> _openSummarySheet(
    BuildContext context,
    DeliveryProvider provider,
  ) async {
    final exportedLabel = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => SummaryReportSheet(summary: provider.summary),
    );

    if (!context.mounted || exportedLabel == null) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('$exportedLabel copied to clipboard.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'Order ${order.trackingCode} moved to ${nextStatus.label}.'
              : 'Could not update delivery status.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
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

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Created delivery ${created.trackingCode}.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _confirmResetDemoData(
    BuildContext context,
    DeliveryProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Demo Data?'),
        content: const Text(
          'This will replace your locally saved deliveries with the original demo orders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    _searchController.clear();
    final resetOk = await provider.resetDemoData();
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          resetOk ? 'Demo deliveries restored.' : 'Failed to reset demo data.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeliveryProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Courier Tracker'),
        actions: [
          IconButton(
            tooltip: 'Operational Summary',
            onPressed: provider.viewState == DeliveryViewState.loaded
                ? () => _openSummarySheet(context, provider)
                : null,
            icon: const Icon(Icons.analytics_outlined),
          ),
          IconButton(
            tooltip: '${themeProvider.themeModeLabel} (tap to switch)',
            onPressed: () => themeProvider.cycleThemeMode(),
            icon: Icon(themeProvider.themeModeIcon),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: provider.viewState == DeliveryViewState.loading
                ? null
                : () => provider.loadOrders(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          PopupMenuButton<_HomeMenuAction>(
            tooltip: 'More options',
            onSelected: (action) {
              switch (action) {
                case _HomeMenuAction.resetDemo:
                  _confirmResetDemoData(context, provider);
                case _HomeMenuAction.simulateError:
                  provider.loadOrders(forceError: true);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<_HomeMenuAction>(
                value: _HomeMenuAction.resetDemo,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.restore_rounded, size: 18),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Reset Demo Data',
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
                    Icon(Icons.wifi_off_rounded, size: 18),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Simulate Network Error',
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
              label: const Text('New Delivery'),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: _buildBody(context, provider),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DeliveryProvider provider) {
    switch (provider.viewState) {
      case DeliveryViewState.initial:
      case DeliveryViewState.loading:
        return const LoadingView();
      case DeliveryViewState.error:
        return ErrorView(
          message: provider.errorMessage ?? 'Unable to load deliveries.',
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
                        ? 'No matching deliveries'
                        : 'No deliveries yet',
                    subtitle: provider.hasActiveFilters
                        ? 'Try adjusting your search query or status filter.'
                        : 'Tap "New Delivery" below to create your first order.',
                    actionLabel: provider.hasActiveFilters
                        ? 'Clear filters'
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
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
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
