import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:injectable/injectable.dart';

enum AppConnectivityStatus { online, offline }

@lazySingleton
class ConnectivityMonitor {
  final Connectivity _connectivity = Connectivity();
  final _controller = StreamController<AppConnectivityStatus>.broadcast();

  ConnectivityMonitor() {
    _connectivity.onConnectivityChanged.listen((results) {
      // connectivity_plus 6.x returns a list of results
      final status = results.contains(ConnectivityResult.none) 
          ? AppConnectivityStatus.offline 
          : AppConnectivityStatus.online;
      _controller.add(status);
    });
  }

  Stream<AppConnectivityStatus> get statusStream => _controller.stream;

  Future<bool> get isOnline async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  void dispose() {
    _controller.close();
  }
}
