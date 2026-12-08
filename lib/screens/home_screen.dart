import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/delivery_provider.dart';
import '../widgets/delivery_card.dart';
import '../widgets/state_views.dart';
import '../widgets/summary_cards.dart';
import 'delivery_detail_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeliveryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Courier Tracker'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: provider.viewState == DeliveryViewState.loading
                ? null
                : () => provider.loadOrders(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          PopupMenuButton<String>(
            tooltip: 'More options',
            onSelected: (value) {
              if (value == 'simulate_error') {
                provider.loadOrders(forceError: true);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'simulate_error',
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
                      TextField(
                        controller: _searchController,
                        onChanged: provider.setSearchQuery,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search by tracking code or recipient...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: provider.searchQuery.isNotEmpty
                              ? IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    provider.setSearchQuery('');
                                  },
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: DeliveryFilter.values.map((filter) {
                          final selected = provider.selectedFilter == filter;
                          return ChoiceChip(
                            label: Text(filter.label),
                            selected: selected,
                            onSelected: (_) => provider.setFilter(filter),
                          );
                        }).toList(),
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
                        : 'Pull down to refresh and check for new assignments.',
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
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      return DeliveryCard(
                        order: order,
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
