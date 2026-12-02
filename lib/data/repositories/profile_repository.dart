import 'package:sakuquest/domain/models/user_profile.dart';

/// The profile is a single record, so it does not use [CrudRepository].
abstract interface class ProfileRepository {
  /// Emits the current profile (null before onboarding) and every update.
  Stream<UserProfile?> watch();
  Future<void> save(UserProfile profile);
}
