import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sakuquest/data/repositories/profile_repository.dart';
import 'package:sakuquest/data/services/photo_picker_service.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/domain/use_cases/calculate_age.dart';
import 'package:sakuquest/domain/use_cases/suggest_coverage_months.dart';

/// ViewModel of the profile form (US-01, US-02).
///
/// Holds the draft of fields that are not plain text (conditions, birth date,
/// gender, photo). Text fields live in the page's controllers.
class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel({
    required ProfileRepository profileRepository,
    required this._photoPickerService,
    this._suggestCoverageMonths = const SuggestCoverageMonths(),
    this._calculateAge = const CalculateAge(),
  }) : _repository = profileRepository {
    _subscription = profileRepository.watch().listen((profile) {
      _profile = profile;
      _isLoaded = true;
      if (!_draftLoaded && profile != null) {
        _conditions = {...profile.conditions};
        _birthDate = profile.birthDate;
        _gender = profile.gender;
        _photoPath = profile.photoPath;
        _draftLoaded = true;
      }
      notifyListeners();
    });
  }

  final ProfileRepository _repository;
  final PhotoPickerService _photoPickerService;
  final SuggestCoverageMonths _suggestCoverageMonths;
  final CalculateAge _calculateAge;
  late final StreamSubscription<UserProfile?> _subscription;

  UserProfile? _profile;
  bool _isLoaded = false;
  bool _draftLoaded = false;
  Set<ProfileCondition> _conditions = {};
  DateTime? _birthDate;
  Gender? _gender;
  String? _photoPath;

  /// False until the repository has emitted for the first time.
  /// Separates "still loading" from "no profile yet".
  bool get isLoaded => _isLoaded;

  /// The saved profile, or null before onboarding.
  UserProfile? get profile => _profile;

  Set<ProfileCondition> get conditions => Set.unmodifiable(_conditions);
  DateTime? get birthDate => _birthDate;
  Gender? get gender => _gender;
  String? get photoPath => _photoPath;

  /// Age in full years from the draft birth date.
  int? get age {
    final birthDate = _birthDate;
    if (birthDate == null) return null;
    return _calculateAge(birthDate: birthDate, today: DateTime.now());
  }

  /// Suggested "jumlah bulan bertahan": OJK minimum from the conditions plus
  /// the age bonus. Null until at least one condition is selected.
  CoverageSuggestion? get coverageSuggestion =>
      _suggestCoverageMonths(conditions: _conditions, age: age);

  /// OJK lower bound; a smaller value is rejected on save.
  int? get minimumMonths => coverageSuggestion?.minimum;

  void setCondition(ProfileCondition condition, bool selected) {
    if (selected) {
      _conditions.add(condition);
    } else {
      _conditions.remove(condition);
    }
    notifyListeners();
  }

  void setBirthDate(DateTime value) {
    _birthDate = DateTime(value.year, value.month, value.day);
    notifyListeners();
  }

  void setGender(Gender? value) {
    _gender = value;
    notifyListeners();
  }

  /// Returns an error message, or null when a photo was picked or cancelled.
  Future<String?> pickPhoto() async {
    try {
      final path = await _photoPickerService.pickFromGallery();
      if (path != null) {
        _photoPath = path;
        notifyListeners();
      }
      return null;
    } on Exception {
      return 'Foto tidak dapat dipilih.';
    }
  }

  void removePhoto() {
    _photoPath = null;
    notifyListeners();
  }

  /// Returns an error message, or null when saved.
  Future<String?> save({
    required String name,
    required int essentialMonthlyExpense,
    required int coverageMonths,
  }) async {
    final birthDate = _birthDate;
    final gender = _gender;
    if (name.trim().isEmpty) return 'Nama wajib diisi.';
    if (birthDate == null) return 'Pilih tanggal lahir.';
    if (birthDate.isAfter(DateTime.now())) {
      return 'Tanggal lahir tidak boleh di masa depan.';
    }
    final minimum = minimumMonths;
    if (minimum == null) return 'Pilih minimal satu kondisi profil.';
    if (coverageMonths < minimum) {
      return 'Jumlah bulan bertahan minimal $minimum bulan sesuai profil.';
    }
    await _repository.save(
      UserProfile(
        name: name.trim(),
        birthDate: birthDate,
        gender: gender,
        photoPath: _photoPath,
        conditions: Set.unmodifiable(_conditions),
        essentialMonthlyExpense: essentialMonthlyExpense,
        coverageMonths: coverageMonths,
      ),
    );
    // Remove photos that were picked or replaced but are no longer used.
    try {
      await _photoPickerService.deleteAllExcept(_photoPath);
    } on Exception {
      // Cleanup failure must not block saving the profile.
    }
    return null;
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
