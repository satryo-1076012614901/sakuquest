import 'package:sakuquest/domain/models/resilience_level.dart';

/// Records of the levels the user has reached. There is no delete, because a
/// reached level is never taken away.
abstract interface class LevelStatusRepository {
  Stream<List<LevelStatus>> watchAll();

  /// Adds the record, or replaces the one of the same level.
  Future<void> save(LevelStatus status);
}
