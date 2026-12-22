import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sakuquest/domain/models/user_profile.dart';
import 'package:sakuquest/ui/core/components/molecules/amount_input_field.dart';
import 'package:sakuquest/ui/core/formatters/date_formatter.dart';
import 'package:sakuquest/ui/core/labels.dart';
import 'package:sakuquest/ui/profile/view_models/profile_view_model.dart';

/// View: identity, profile conditions, essential monthly expense (P) and
/// "jumlah bulan bertahan" (N) (US-01, US-02).
///
/// With [isOnboarding] the page is the first screen of the app: there is no
/// back button, and saving lets OnboardingGate switch to the home screen.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.isOnboarding = false});

  final bool isOnboarding;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _birthDate = TextEditingController();
  final _expense = TextEditingController();
  final _months = TextEditingController();

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileViewModel>().profile;
    if (profile != null) {
      _name.text = profile.name;
      _birthDate.text = formatDate(profile.birthDate);
      _expense.text = profile.essentialMonthlyExpense.toString();
      _months.text = profile.coverageMonths.toString();
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _birthDate.dispose();
    _expense.dispose();
    _months.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOnboarding ? 'Lengkapi Profil' : 'Profil'),
        automaticallyImplyLeading: !widget.isOnboarding,
      ),
      body: Consumer<ProfileViewModel>(
        builder: (context, vm, _) => Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (widget.isOnboarding)
                const Padding(
                  padding: EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Isi profil terlebih dahulu. Data ini dipakai untuk menghitung '
                    'target Dana Kehilangan Penghasilan (Level 3).',
                  ),
                ),
              _PhotoSection(
                photoPath: vm.photoPath,
                onPick: () => _pickPhoto(vm),
                onRemove: vm.removePhoto,
              ),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nama'),
                textCapitalization: TextCapitalization.words,
                validator: (value) =>
                    (value == null || value.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _birthDate,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Tanggal lahir',
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                  helperText: vm.age == null ? null : 'Usia: ${vm.age} tahun',
                ),
                onTap: () => _pickBirthDate(vm),
                validator: (_) => vm.birthDate == null ? 'Wajib diisi' : null,
              ),
              DropdownButtonFormField<Gender?>(
                initialValue: vm.gender,
                decoration: const InputDecoration(labelText: 'Gender (opsional)'),
                items: [
                  const DropdownMenuItem<Gender?>(child: Text('Tidak diisi')),
                  for (final gender in Gender.values)
                    DropdownMenuItem<Gender?>(
                      value: gender,
                      child: Text(genderLabel(gender)),
                    ),
                ],
                onChanged: vm.setGender,
              ),
              const SizedBox(height: 24),
              Text(
                'Kondisi yang sesuai (boleh lebih dari satu)',
                style: textTheme.titleSmall,
              ),
              for (final condition in ProfileCondition.values)
                CheckboxListTile(
                  title: Text(profileConditionLabel(condition)),
                  value: vm.conditions.contains(condition),
                  onChanged: (selected) => _toggle(vm, condition, selected ?? false),
                ),
              const SizedBox(height: 16),
              AmountInputField(
                controller: _expense,
                label: 'Estimasi pengeluaran pokok per bulan',
              ),
              TextFormField(
                controller: _months,
                decoration: InputDecoration(
                  labelText: 'Jumlah bulan bertahan',
                  helperText: _monthsHelper(vm),
                  helperMaxLines: 2,
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) =>
                    int.tryParse(value ?? '') == null ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => _save(vm),
                child: Text(widget.isOnboarding ? 'Simpan dan mulai' : 'Simpan profil'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _monthsHelper(ProfileViewModel vm) {
    final suggestion = vm.coverageSuggestion;
    if (suggestion == null) return 'Pilih kondisi profil terlebih dahulu';
    if (suggestion.ageBonus == 0) {
      return 'Saran ${suggestion.suggested} bulan sesuai patokan OJK';
    }
    return 'Saran ${suggestion.suggested} bulan: OJK ${suggestion.minimum} + '
        'usia ${suggestion.ageBonus}. Minimal ${suggestion.minimum} bulan.';
  }

  /// Raises the months field to the suggestion when it is empty or lower.
  void _applySuggestion(ProfileViewModel vm) {
    final suggested = vm.coverageSuggestion?.suggested;
    final current = int.tryParse(_months.text);
    if (suggested != null && (current == null || current < suggested)) {
      _months.text = suggested.toString();
    }
  }

  void _toggle(ProfileViewModel vm, ProfileCondition condition, bool selected) {
    vm.setCondition(condition, selected);
    _applySuggestion(vm);
  }

  Future<void> _pickBirthDate(ProfileViewModel vm) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
      helpText: 'Pilih tanggal lahir',
    );
    if (picked == null) return;
    vm.setBirthDate(picked);
    _birthDate.text = formatDate(picked);
    _applySuggestion(vm);
  }

  Future<void> _pickPhoto(ProfileViewModel vm) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await vm.pickPhoto();
    if (error != null) messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _save(ProfileViewModel vm) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = await vm.save(
      name: _name.text,
      essentialMonthlyExpense: int.parse(_expense.text),
      coverageMonths: int.parse(_months.text),
    );
    // After onboarding the home screen opens, which already confirms the save.
    if (error == null && widget.isOnboarding) return;
    messenger.showSnackBar(SnackBar(content: Text(error ?? 'Profil tersimpan.')));
  }
}

/// Optional profile photo with pick and remove actions.
class _PhotoSection extends StatelessWidget {
  const _PhotoSection({
    required this.photoPath,
    required this.onPick,
    required this.onRemove,
  });

  final String? photoPath;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundImage: path == null ? null : FileImage(File(path)),
          child: path == null ? const Icon(Icons.person_outline, size: 40) : null,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(path == null ? 'Pilih foto (opsional)' : 'Ganti foto'),
            ),
            if (path != null)
              TextButton(onPressed: onRemove, child: const Text('Hapus foto')),
          ],
        ),
      ],
    );
  }
}
