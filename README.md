# SakuQuest

*Naik level keuanganmu, satu saku demi satu saku.*

SakuQuest adalah aplikasi pengelolaan keuangan pribadi untuk Android yang
dibangun dengan Flutter. Aplikasi ini menggabungkan **pos anggaran virtual**
(sisa jatah per keperluan, dengan pemindahan jatah antarpos) dan **tiga level
ketahanan finansial**:

1. **Dana Insiden**: target = jumlah estimasi biaya dari daftar risiko pengguna.
2. **Lunas Utang Konsumtif**: sisa pokok utang konsumtif = 0.
3. **Dana Kehilangan Penghasilan**: target = (pengeluaran pokok bulanan +
   cicilan produktif) × jumlah bulan bertahan. Jumlah bulan disarankan dari
   patokan OJK sesuai profil pengguna, ditambah penyesuaian berdasarkan usia.

Repository ini adalah proyek mata kuliah Mobile Programming, Universitas Ciputra
Online Learning (AFL 2: implementasi MVVM, AFL 3: pengujian, ALP: final project).

## MVVM di aplikasi ini

| Lapisan | Tanggung jawab | Lokasi |
|---|---|---|
| **Model** | Entity, aturan bisnis, akses data | `lib/domain/models`, `lib/domain/use_cases`, `lib/data/repositories`, `lib/data/services` |
| **ViewModel** | State dan aksi setiap layar; meng-extend `ChangeNotifier` | `lib/ui/<fitur>/view_models` |
| **View** | Widget Flutter; mendengarkan perubahan dengan `Consumer` dari `provider` | `lib/ui/<fitur>/widgets`, `lib/ui/core/components` |

Data mengalir satu arah:

```
View --(aksi pengguna)--> ViewModel --> Repository --> database Drift terenkripsi
View <--(rebuild Consumer)-- ViewModel.notifyListeners() <-- stream Repository.watchAll()
```

- **Entity**: `UserProfile`, `Envelope` (pos), `Transaction`, `RiskItem`, `Debt`,
  `LevelStatus`.
- **Repository** (CRUD): satu interface per entity (`EnvelopeRepository`, dst.)
  dengan dua implementasi: `Local*Repository` (Drift, dipakai aplikasi) dan
  `InMemory*Repository` (dipakai widget test). Setiap repository menyediakan `watchAll()`,
  sehingga ViewModel selalu menerima data terbaru setelah ada perubahan.
- **Service**: `PhotoPickerService` memilih foto profil dari galeri dan
  menyimpannya secara permanen di folder privat aplikasi. `DatabaseKeyService`
  menyimpan kunci enkripsi database.
- **Use case** (fungsi murni, tanpa import Flutter): `CalculateBalances`,
  `CalculateLevelTarget`, `ValidateTransfer`, `MinimumCoverageMonths`,
  `SuggestCoverageMonths`, `CalculateAge`, `EvaluateLevelProgress`,
  `SuggestAllocation`.
- **ViewModel**: `DashboardViewModel`, `EnvelopeListViewModel`,
  `TransactionListViewModel`, `RiskListViewModel`, `DebtListViewModel`,
  `ProfileViewModel`.
- **View**: Lengkapi Profil (onboarding), Beranda, Pos, Transaksi, Risiko,
  Utang, dan Profil.

### Komponen UI: Atomic Design

| Tingkat | Contoh |
|---|---|
| Atoms | `AmountText`, `SectionTitle`, `StatusBadge` |
| Molecules | `AmountInputField`, `LabelValueRow`, `EmptyState`, dialog konfirmasi |
| Organisms | `EnvelopeCard`, `LevelProgressCard`, `SuggestionCard` |
| Templates | `ListPageTemplate` |
| Pages | Widget `*Page`; satu-satunya tingkat yang berinteraksi dengan ViewModel |

## Alasan memilih MVVM

- **Pemisahan tanggung jawab.** Aturan keuangan (saldo pos, target level,
  validasi pemindahan, saran jumlah bulan bertahan) berada di class Dart biasa,
  sehingga dapat diuji dengan unit test tanpa widget. Widget hanya bertugas
  menampilkan state.
- **Sumber data dapat diganti.** View dan ViewModel bergantung pada interface
  repository, bukan pada media penyimpanan. Karena itu repository in-memory dari
  AFL 2 dapat diganti dengan database terenkripsi tanpa mengubah logika
  ViewModel.
- **Mudah diuji.** ViewModel menerima repository dan service melalui
  constructor, sehingga test dapat memakai repository atau service tiruan (fake).
- **Sesuai panduan resmi.** Struktur ini mengikuti panduan arsitektur aplikasi
  Flutter: View dan ViewModel di UI layer, Repository dan Service di data layer.
- **provider + ChangeNotifier** adalah pendekatan state management yang
  diwajibkan tugas ini dan mudah dipelajari.

## Aturan level

- Level terbuka berurutan. Status setiap level adalah terkunci, aktif, tercapai,
  atau tercapai dengan mode isi ulang.
- Level yang sudah tercapai tidak pernah turun. Bila dananya terpakai atau
  targetnya naik, level masuk mode isi ulang sampai targetnya terpenuhi lagi.
- Level 1 belum dapat tercapai selama daftar risiko kosong. Level 2 langsung
  tercapai saat terbuka bila tidak ada utang konsumtif.
- Saran alokasi mendahulukan level terendah yang sedang diisi ulang, lalu level
  aktif. Nominalnya adalah nilai terkecil antara kekurangan level itu dan dana
  yang belum dialokasikan. Saat Level 2 menjadi prioritas, tidak ada saran
  alokasi karena dana sebaiknya dipakai melunasi utang.
- Pengeluaran dapat ditautkan ke utang. Hanya porsi pokoknya yang mengurangi
  sisa utang; menghapus transaksi itu mengembalikan sisa pokoknya.
- Pos yang memiliki riwayat transaksi diarsipkan saat dihapus, dan hanya bila
  saldonya Rp0.

## Penyimpanan terenkripsi

Data disimpan di satu file SQLite (`sakuquest.db`) yang dienkripsi dengan
SQLite3MultipleCiphers dalam format SQLCipher 4.

- Kunci acak 32 byte dibuat saat aplikasi pertama kali dibuka dan disimpan lewat
  `flutter_secure_storage` (Android Keystore), tidak pernah di dalam kode.
- Backup otomatis Android dinonaktifkan, karena kunci di Keystore tidak ikut
  dicadangkan sehingga database hasil pemulihan tidak akan dapat dibuka.
- Bila kunci hilang, aplikasi menampilkan pesan dan tidak menghapus file data.
- Foto profil **tidak** ikut dienkripsi; file-nya berada di folder privat aplikasi.

Artefak yang dapat dipakai ulang oleh implementasi lain: skema SQL di
`spec/schema/` dan test vector JSON di `spec/test_vectors/`. Keduanya diperiksa
oleh unit test.

## Cara menjalankan

Kebutuhan: Flutter 3.50.x (stable), Android SDK, serta perangkat atau emulator
Android 11 (API 30) ke atas.

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Keterbatasan saat ini

- Data hanya ada di satu perangkat dan hilang bila aplikasi dihapus.
- Badge, streak, pengingat, kunci aplikasi, dan input berbasis AI belum
  diimplementasikan.
- Pengeluaran yang melebihi saldo pos tetap diizinkan setelah peringatan,
  sedangkan pemindahan yang melebihi saldo pos asal ditolak.
- Penyesuaian jumlah bulan bertahan berdasarkan usia (+2 bulan untuk setiap
  5 tahun penuh di atas usia 25) adalah asumsi pengembang dan belum memiliki
  sumber data pendukung.

## Refleksi

Tugas ini mengubah proposal SakuQuest menjadi aplikasi Flutter yang berjalan
dengan arsitektur MVVM. Pelajaran utama yang saya dapat adalah menempatkan
setiap logika di lapisan yang tepat. Aturan keuangan, seperti saldo pos, target
level, validasi pemindahan, dan saran jumlah bulan bertahan, ditempatkan di use
case Dart murni tanpa import Flutter sehingga dapat diuji secara terpisah.
ViewModel meng-extend `ChangeNotifier`, mendengarkan stream dari repository,
dan menyediakan state yang siap ditampilkan, sedangkan View hanya menampilkan
state tersebut melalui `Consumer`. Karena ViewModel bergantung pada interface
repository, penyimpanan in-memory sementara nantinya dapat diganti dengan
database terenkripsi tanpa mengubah layar.

Tantangan terbesar adalah perbedaan antara rencana awal dan tugas ini: proposal
menggunakan Bloc/Cubit, sedangkan tugas mewajibkan provider dan
`ChangeNotifier`, sehingga saya memindahkan seluruh proyek ke satu pola agar
tidak memelihara dua pola sekaligus. Tantangan lainnya adalah kebutuhan yang
berubah selama pengembangan (onboarding sebelum dashboard, tambahan data
profil, dan aturan jumlah bulan bertahan berdasarkan usia) serta menjaga hasil
analyzer dan test tetap bersih di tengah tenggat yang ketat.

## AFL 3 - Unit & Widget Testing

### Fungsionalitas yang dipilih

**Pencatatan transaksi dan validasi pemindahan antarpos** (US-04, US-05,
US-06). Pengguna mencatat pemasukan, alokasi, pengeluaran, atau pemindahan
jatah antarpos melalui form, lalu ViewModel memvalidasi data tersebut sebelum
menyimpannya.

Bagian ini cocok untuk unit testing karena:

- `TransactionListViewModel` hanya bergantung pada interface repository. Di
  test, repository diganti dengan fake atau implementasi in-memory, sehingga test tidak menyentuh database, platform
  channel, atau widget.
- Input dan output-nya jelas: sebuah `TransactionDraft` masuk, lalu keluar
  pesan error (atau `null`), transaksi yang tersimpan, dan saldo pos yang
  dihitung ulang.
- Logikanya punya banyak cabang (satu per jenis transaksi, ditambah aturan
  pemindahan), termasuk nilai batas seperti nominal 0 dan pemindahan yang
  persis sama dengan saldo.

`TransactionFormDialog` dipilih untuk widget test karena tampilannya berubah
sesuai interaksi: pesan validasi muncul setelah tombol **Simpan** ditekan, dan
field pos berubah sesuai jenis transaksi.

### Logika yang diuji

- `addTransaction(draft)`: nominal harus lebih dari 0; alokasi wajib punya pos
  tujuan; pengeluaran wajib punya pos asal; pemindahan wajib punya pos asal dan
  pos tujuan yang berbeda, dan nominalnya tidak boleh melebihi saldo pos asal
  (pesan error menyebutkan saldo yang tersedia). Draft yang tidak valid tidak
  disimpan; draft yang valid disimpan dan saldo pos diperbarui.
- `insufficientBalanceFor(draft)`: mengembalikan saldo tersedia sebagai
  peringatan bila pengeluaran melebihi saldo pos asal, selain itu `null`.
- `TransactionFormDialog`: validasi form, field pos yang tampil sesuai jenis
  transaksi, dan `TransactionDraft` yang dikembalikan saat form valid.

Setiap test mengikuti pola **Arrange-Act-Assert** dengan komentar `// Arrange`,
`// Act`, dan `// Assert`.

### Daftar test case

Unit test: `test/ui/transactions/transaction_list_view_model_test.dart`

| Test | Yang diverifikasi |
|---|---|
| rejects an amount of 0 | Nominal 0 ditolak dengan pesan "Nominal harus lebih dari 0." dan tidak disimpan |
| rejects an allocation without a target envelope | Alokasi tanpa pos tujuan ditolak ("Pilih pos tujuan.") |
| rejects an expense without a source envelope | Pengeluaran tanpa pos asal ditolak ("Pilih pos asal.") |
| rejects a transfer without a target envelope | Pemindahan tanpa pos tujuan ditolak ("Pilih pos asal dan pos tujuan.") |
| rejects a transfer to the same envelope | Pemindahan ke pos yang sama ditolak |
| rejects a transfer above the source balance and shows the available amount | Pemindahan Rp300.001 dari pos bersaldo Rp300.000 ditolak, pesan menyebutkan "Rp300.000", saldo tidak berubah |
| accepts a transfer of exactly the source balance | Nilai batas: pemindahan seluruh saldo diterima, saldo pos asal menjadi 0 dan pos tujuan bertambah |
| saves an income with its note and adds it to the unallocated amount | Pemasukan tersimpan (jenis, nominal, catatan, waktu UTC) dan dana belum dialokasikan bertambah |
| returns the available balance when the expense is larger | Peringatan saldo kurang mengembalikan saldo pos asal |
| returns null when the expense equals the balance | Nilai batas: pengeluaran sama dengan saldo tidak memicu peringatan |
| returns null for a transaction that is not an expense | Peringatan hanya berlaku untuk pengeluaran |

Widget test: `test/ui/transactions/transaction_form_dialog_test.dart`

| Test | Yang diverifikasi |
|---|---|
| shows validation messages when an empty form is submitted | "Wajib diisi" dan "Wajib dipilih" muncul, dialog tetap terbuka |
| hides the envelope fields when the type is income | Memilih "Pemasukan" menyembunyikan field "Dari pos" dan "Ke pos" |
| shows both envelope fields when the type is transfer | Memilih "Pemindahan" menampilkan field "Dari pos" dan "Ke pos" |
| returns a draft with the entered values when the form is valid | Dialog tertutup dan mengembalikan `TransactionDraft` sesuai input (catatan di-trim) |

### Cara menjalankan

```bash
flutter test
```

Hanya test AFL 3:

```bash
flutter test test/ui/transactions
```

### Hasil terakhir

- `flutter test`: **33 test lulus** (15 test AFL 3 dan 18 test yang sudah ada).
- `flutter analyze`: No issues found.

Line coverage dari test AFL 3 saja (`flutter test --coverage test/ui/transactions`):

| File | Coverage |
|---|---|
| `lib/ui/transactions/view_models/transaction_list_view_model.dart` | 86,0% (49/57) |
| `lib/ui/transactions/widgets/transaction_form_dialog.dart` | 94,7% (54/57) |
| `lib/ui/transactions/view_models/transaction_draft.dart` | 100% (1/1) |
| `lib/domain/use_cases/validate_transfer.dart` | 100% (4/4) |
| `lib/ui/core/components/molecules/amount_input_field.dart` | 100% (9/9) |

Baris yang belum tercakup di ViewModel adalah `envelopeName`, `updateTransaction`,
dan `deleteTransaction`, yang berada di luar logika validasi yang dipilih.

## Pengujian setelah AFL 3

| Lokasi | Yang diuji |
|---|---|
| `test/data/encrypted_database_test.dart` | File database tidak terbaca tanpa kunci, sesuai format SQLCipher 4, dan data tetap ada setelah dibuka ulang |
| `test/data/local_repositories_test.dart` | CRUD setiap repository Drift |
| `test/data/schema_test.dart` | `spec/schema/` sama dengan skema yang dibuat Drift |
| `test/data/migration_test.dart` | Database versi 1 naik ke versi 2 tanpa kehilangan data |
| `test/spec/test_vectors_test.dart` | Use case terhadap test vector JSON, termasuk aturan level dan saran alokasi |
| `test/ui/dashboard/dashboard_view_model_test.dart` | Level tercapai, mode isi ulang (US-11), dan saran alokasi |
| `test/ui/transactions/debt_payment_and_allocation_test.dart` | Batas alokasi, pengembalian alokasi, pembayaran utang, dan arsip pos |
| `integration_test/main_flow_test.dart` | Automated UI test: onboarding, risiko, pemasukan, alokasi, pengeluaran, saran alokasi, level tercapai, lalu mulai ulang |

Integration test dijalankan di emulator:

```bash
flutter test integration_test -d <id emulator>
```

Jangan menjalankannya di ponsel yang berisi data SakuQuest, karena aplikasi
dipasang ulang dan datanya dapat terhapus.
