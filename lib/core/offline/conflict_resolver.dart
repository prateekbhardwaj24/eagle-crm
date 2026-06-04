import 'package:injectable/injectable.dart';

enum ConflictResolutionStrategy { lastWriteWins, serverWins, manualMerge }

@lazySingleton
class ConflictResolver {
  T resolve<T>({
    required T clientVersion,
    required T serverVersion,
    ConflictResolutionStrategy strategy = ConflictResolutionStrategy.lastWriteWins,
  }) {
    switch (strategy) {
      case ConflictResolutionStrategy.lastWriteWins:
        return clientVersion;
      case ConflictResolutionStrategy.serverWins:
        return serverVersion;
      case ConflictResolutionStrategy.manualMerge:
        // In a real app, this would trigger a UI callback
        return clientVersion;
    }
  }
}
