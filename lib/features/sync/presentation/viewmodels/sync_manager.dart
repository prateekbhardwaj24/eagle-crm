import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';
import 'package:eagle_crm/features/sync/domain/repositories/sync_repository.dart';
import 'package:eagle_crm/features/sync/data/models/pending_operation_model.dart';

class SyncManager {
  final SyncRepository syncRepository;
  final Connectivity connectivity;
  final Logger logger = Logger();
  
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _isSyncing = false;

  SyncManager({
    required this.syncRepository,
    required this.connectivity,
  });

  void initialize() {
    _connectivitySubscription = connectivity.onConnectivityChanged.listen((results) {
      if (results.isNotEmpty && results.any((result) => result != ConnectivityResult.none)) {
        logger.i('Internet restored. Starting sync...');
        processQueue();
      }
    });
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }

  Future<void> processQueue() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final operations = await syncRepository.getPendingOperations();
      if (operations.isEmpty) {
        logger.d('No pending operations to sync.');
        _isSyncing = false;
        return;
      }

      logger.i('Processing ${operations.length} pending operations...');

      for (var op in operations) {
        final result = await syncRepository.pushOperationToServer(op);
        
        result.fold(
          (failure) {
            logger.e('Failed to sync operation ${op.id}: ${failure.message}');
          },
          (_) async {
            logger.i('Successfully synced operation ${op.id}');
            await syncRepository.removeOperation(op.id);
          },
        );
      }
    } finally {
      _isSyncing = false;
    }
  }
}
