import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/checkpoint.dart';
import '../services/checkpoint_service.dart';
import 'providers.dart';

/// Provider untuk CheckpointService
final checkpointServiceProvider = Provider<CheckpointService>((ref) {
  return CheckpointService(firestore: ref.read(firestoreProvider));
});

/// Provider stream untuk checkpoint dalam touring
final checkpointsStreamProvider = StreamProvider.family
    .autoDispose<List<Checkpoint>, String>((ref, touringId) {
      final service = ref.read(checkpointServiceProvider);
      return service.checkpointsStream(touringId);
    });
