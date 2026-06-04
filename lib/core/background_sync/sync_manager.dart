import 'package:workmanager/workmanager.dart';
import 'package:injectable/injectable.dart';
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';

@lazySingleton
class SyncManager {
  static const String syncTaskName = "com.eagle_crm.sync_task";
  final SyncRepository _syncRepository;

  SyncManager(this._syncRepository);

  void initialize() {
    Workmanager().initialize(
      callbackDispatcher,
    );
  }

  void schedulePeriodicSync() {
    Workmanager().registerPeriodicTask(
      "1",
      syncTaskName,
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  Future<void> runImmediateSync() async {
    // Manually trigger sync repository to process queue
    await _syncRepository.syncPendingOperations();
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // In a real app, you'd need to re-initialize DI here to get the repository
    // For V1, we simulate the background work
    return Future.value(true);
  });
}
