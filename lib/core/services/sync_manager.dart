import 'package:connectivity_plus/connectivity_plus.dart';
import '../../data/services/sync_service.dart';
import 'database_service.dart';
import 'storage_service.dart';
import '../constants/app_constants.dart';

class SyncManager {
  final SyncService _syncService = SyncService();
  final DatabaseService _databaseService = DatabaseService();
  final Connectivity _connectivity = Connectivity();

  Future<bool> isOnline() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> performFullSync() async {
    if (!await isOnline()) return;

    try {
      final deviceId = StorageService.getString(AppConstants.keyDeviceId);
      final lastSyncTime = DateTime.fromMillisecondsSinceEpoch(
        StorageService.getInt(AppConstants.keyLastSyncTime) ?? 0
      );

      // Get pending changes from local database
      final pendingChanges = await _databaseService.getSyncQueue();

      // Prepare sync request
      final syncItems = pendingChanges.map((change) {
        return SyncItem(
          entityType: change['entityType'],
          entityId: change['entityId'],
          operation: change['operation'],
          clientVersion: 1, // TODO: Implement versioning
          payload: {}, // TODO: Parse payload from string
        );
      }).toList();

      final syncRequest = SyncRequest(
        deviceId: deviceId ?? '',
        lastSyncTime: lastSyncTime,
        data: syncItems,
      );

      // Perform sync
      final response = await _syncService.performSync(syncRequest);

      if (response.success) {
        // Clear processed items from sync queue
        for (var item in pendingChanges) {
          await _databaseService.removeFromSyncQueue(item['id']);
        }

        // Update last sync time
        await StorageService.setInt(
          AppConstants.keyLastSyncTime,
          DateTime.now().millisecondsSinceEpoch
        );

        // TODO: Apply server changes to local database
      }
    } catch (e) {
      // Handle sync failure
      print('Sync failed: $e');
    }
  }

  Future<void> performDeltaSync() async {
    if (!await isOnline()) return;

    try {
      final deviceId = StorageService.getString(AppConstants.keyDeviceId);
      final lastSyncTime = DateTime.fromMillisecondsSinceEpoch(
        StorageService.getInt(AppConstants.keyLastSyncTime) ?? 0
      );

      final deltaResponse = await _syncService.getDeltaChanges(
        lastSyncTime: lastSyncTime,
        deviceId: deviceId ?? '',
      );

      // TODO: Apply delta changes to local database

      // Update last sync time
      await StorageService.setInt(
        AppConstants.keyLastSyncTime,
        deltaResponse.timestamp.millisecondsSinceEpoch
      );
    } catch (e) {
      print('Delta sync failed: $e');
    }
  }

  Future<void> queueForSync(String entityType, String entityId, String operation, Map<String, dynamic> payload) async {
    await _databaseService.addToSyncQueue(entityType, entityId, operation, payload);

    // Try to sync immediately if online
    if (await isOnline()) {
      await performFullSync();
    }
  }

  Future<void> syncMenuItems() async {
    if (!await isOnline()) return;

    try {
      // TODO: Implement menu items sync from backend
      // This would fetch all menu items and update local database
    } catch (e) {
      print('Menu sync failed: $e');
    }
  }

  Future<void> syncCategories() async {
    if (!await isOnline()) return;

    try {
      // TODO: Implement categories sync from backend
      // This would fetch all categories and update local database
    } catch (e) {
      print('Categories sync failed: $e');
    }
  }

  Future<void> syncOrders() async {
    if (!await isOnline()) return;

    try {
      // TODO: Implement orders sync from backend
      // This would fetch all orders and update local database
    } catch (e) {
      print('Orders sync failed: $e');
    }
  }
}