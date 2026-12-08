import 'package:courier_app/core/constants/app_constants.dart';
import 'package:courier_app/core/errors/app_failure.dart';
import 'package:courier_app/features/deliveries/data/datasources/delivery_local_datasource.dart';
import 'package:courier_app/features/deliveries/data/repositories/courier_delivery_repository.dart';
import 'package:courier_app/features/deliveries/domain/entities/delivery_order.dart';
import 'package:courier_app/features/deliveries/presentation/providers/delivery_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  CourierDeliveryRepository createRepository() =>
      CourierDeliveryRepository(networkDelay: Duration.zero);

  group('DeliveryProvider', () {
    test('loads initial demo orders and computes summary counts', () async {
      final provider = DeliveryProvider(repository: createRepository());
      await provider.loadOrders();

      expect(provider.viewState, DeliveryViewState.loaded);
      expect(provider.totalCount, 6);
      expect(provider.activeCount, 4);
      expect(provider.deliveredCount, 2);
    });

    test(
      'filters by status and searches by tracking code or recipient',
      () async {
        final provider = DeliveryProvider(repository: createRepository());
        await provider.loadOrders();

        provider.setFilter(DeliveryFilter.delivered);
        expect(provider.filteredOrders.length, 2);

        provider.setFilter(DeliveryFilter.active);
        expect(provider.filteredOrders.length, 4);

        provider.setSearchQuery('aysel');
        expect(provider.filteredOrders.length, 1);
        expect(provider.filteredOrders.first.trackingCode, 'TRK-2601');

        provider.clearFilters();
        expect(provider.selectedFilter, DeliveryFilter.all);
        expect(provider.searchQuery, isEmpty);
        expect(provider.filteredOrders.length, 6);
      },
    );

    test(
      'sorts orders by Newest First, Highest Fee, and Status Priority',
      () async {
        final provider = DeliveryProvider(repository: createRepository());
        await provider.loadOrders();

        provider.setSortOption(DeliverySortOption.highestFee);
        expect(provider.filteredOrders.first.fee, 7.50);
        expect(provider.filteredOrders.last.fee, 3.80);

        provider.setSortOption(DeliverySortOption.statusPriority);
        expect(provider.filteredOrders.first.status, DeliveryStatus.pending);
        expect(provider.filteredOrders.last.status, DeliveryStatus.delivered);

        provider.setSortOption(DeliverySortOption.newestFirst);
        expect(provider.filteredOrders.first.trackingCode, 'TRK-2605');
      },
    );

    test(
      'adds order with notes, edits notes, and persists across reloads',
      () async {
        final provider = DeliveryProvider(repository: createRepository());
        await provider.loadOrders();

        final created = await provider.addOrder(
          recipientName: 'Kamran Rustamov',
          address: 'Fountain Square 10, Baku',
          estimatedTime: '30 mins',
          fee: 8.25,
          notes: 'Ring bell twice',
        );

        expect(created, isNotNull);
        expect(created!.trackingCode, startsWith('TRK-'));
        expect(created.notes, 'Ring bell twice');
        expect(created.statusHistory.length, 1);

        final updatedNotes = await provider.updateOrderNotes(
          created.id,
          'Leave at front desk',
        );
        expect(updatedNotes, isTrue);

        final reloadedProvider = DeliveryProvider(
          repository: createRepository(),
        );
        await reloadedProvider.loadOrders();

        final restored = reloadedProvider.getOrderById(created.id);
        expect(restored?.recipientName, 'Kamran Rustamov');
        expect(restored?.notes, 'Leave at front desk');
      },
    );

    test(
      'advances status with history entry, deletes, and resets demo data',
      () async {
        final provider = DeliveryProvider(repository: createRepository());
        await provider.loadOrders();

        final pendingOrder = provider.getOrderById('ord-102')!;
        expect(pendingOrder.statusHistory.length, 1);

        final advanced = await provider.advanceOrderStatus(pendingOrder.id);
        expect(advanced, isTrue);

        final updatedOrder = provider.getOrderById(pendingOrder.id)!;
        expect(updatedOrder.status, DeliveryStatus.pickedUp);
        expect(updatedOrder.statusHistory.length, 2);
        expect(updatedOrder.statusHistory.last.status, DeliveryStatus.pickedUp);

        final deleted = await provider.deleteOrder(pendingOrder.id);
        expect(deleted, isTrue);
        expect(provider.totalCount, 5);

        final resetOk = await provider.resetDemoData();
        expect(resetOk, isTrue);
        expect(provider.totalCount, 6);
        expect(
          provider.getOrderById('ord-102')?.status,
          DeliveryStatus.pending,
        );
      },
    );

    test('recovers gracefully from corrupted JSON in local storage', () async {
      SharedPreferences.setMockInitialValues({
        DeliveryLocalDataSource.storageKey: '{not-valid-json[',
      });

      final provider = DeliveryProvider(repository: createRepository());
      await provider.loadOrders();

      expect(provider.viewState, DeliveryViewState.loaded);
      expect(provider.totalCount, 6);
    });

    test('handles forced network error and recovers on retry', () async {
      final provider = DeliveryProvider(repository: createRepository());
      await provider.loadOrders(forceError: true);

      expect(provider.viewState, DeliveryViewState.error);
      expect(provider.errorMessage, isNotNull);

      await provider.loadOrders();
      expect(provider.viewState, DeliveryViewState.loaded);
      expect(provider.totalCount, 6);
    });

    test(
      'switches Delivered filter to All when a new order is added',
      () async {
        final provider = DeliveryProvider(repository: createRepository());
        await provider.loadOrders();

        provider.setFilter(DeliveryFilter.delivered);
        final created = await provider.addOrder(
          recipientName: 'Nihad Aliyev',
          address: 'Narimanov Ave 5, Baku',
          estimatedTime: '45 mins',
          fee: 5.00,
        );

        expect(created, isNotNull);
        expect(provider.selectedFilter, DeliveryFilter.all);
        expect(
          provider.filteredOrders.any((order) => order.id == created!.id),
          isTrue,
        );
      },
    );

    test('repository rejects invalid status regressions', () async {
      final repository = createRepository();
      await repository.fetchOrders();

      await expectLater(
        () => repository.updateOrderStatus('ord-101', DeliveryStatus.pending),
        throwsA(isA<AppFailure>()),
      );
    });

    test(
      'filters High Fee orders, duplicates order, and computes summary',
      () async {
        final provider = DeliveryProvider(repository: createRepository());
        await provider.loadOrders();

        provider.setFilter(DeliveryFilter.highFee);
        expect(
          provider.filteredOrders.every(
            (order) => order.fee >= AppConstants.highFeeThreshold,
          ),
          isTrue,
        );
        expect(provider.filteredOrders.length, 3);

        final duplicated = await provider.duplicateOrder('ord-101');
        expect(duplicated, isNotNull);
        expect(duplicated!.id, isNot('ord-101'));
        expect(duplicated.trackingCode, isNot('TRK-2601'));
        expect(duplicated.recipientName, 'Aysel Mammadova');
        expect(duplicated.status, DeliveryStatus.pending);
        expect(duplicated.notes, 'Call on arrival; gate code #4421.');
        expect(provider.totalCount, 7);

        expect(provider.summary.totalOrders, 7);
        expect(provider.summary.totalFees, closeTo(35.50, 0.001));
      },
    );

    test('exports and restores valid JSON backup and persists it', () async {
      final provider = DeliveryProvider(repository: createRepository());
      await provider.loadOrders();

      final backupJson = provider.exportBackupJson();
      await provider.deleteOrder('ord-101');
      expect(provider.totalCount, 5);

      final restoredCount = await provider.importBackupJson(backupJson);
      expect(restoredCount, 6);
      expect(provider.totalCount, 6);
      expect(provider.getOrderById('ord-101'), isNotNull);

      final reloaded = DeliveryProvider(repository: createRepository());
      await reloaded.loadOrders();
      expect(reloaded.totalCount, 6);
    });

    test(
      'rejects malformed, invalid-schema, and duplicate-code JSON backups',
      () async {
        final provider = DeliveryProvider(repository: createRepository());
        await provider.loadOrders();

        expect(await provider.importBackupJson('{bad json'), isNull);
        expect(provider.errorMessage, contains('Malformed JSON'));

        expect(await provider.importBackupJson('{"orders": []}'), isNull);
        expect(provider.errorMessage, contains('no delivery orders'));

        const invalidFeeJson = '''
      [
        {
          "id": "ord-x",
          "trackingCode": "TRK-9991",
          "recipientName": "Test",
          "address": "Baku",
          "status": "pending",
          "estimatedTime": "20 mins",
          "fee": -5
        }
      ]
      ''';
        expect(await provider.importBackupJson(invalidFeeJson), isNull);
        expect(provider.errorMessage, contains('Invalid fee'));

        const duplicateCodeJson = '''
      [
        {
          "id": "ord-1",
          "trackingCode": "TRK-8888",
          "recipientName": "A",
          "address": "Addr 1",
          "status": "pending",
          "estimatedTime": "20 mins",
          "fee": 5
        },
        {
          "id": "ord-2",
          "trackingCode": "TRK-8888",
          "recipientName": "B",
          "address": "Addr 2",
          "status": "pending",
          "estimatedTime": "20 mins",
          "fee": 6
        }
      ]
      ''';
        expect(await provider.importBackupJson(duplicateCodeJson), isNull);
        expect(provider.errorMessage, contains('Duplicate tracking code'));
      },
    );
  });
}
