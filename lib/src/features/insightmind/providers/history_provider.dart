import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/screening_record.dart';
import '../data/repositories/history_repository.dart';

/// Provider utama untuk instance repository.
/// Digunakan agar satu instance HistoryRepository bisa diakses dari mana saja.
final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository();
});

/// Provider untuk mengambil seluruh data history screening dari Hive.
/// AutoDispose agar selalu segar saat dipanggil ulang.
final historyListProvider =
    FutureProvider.autoDispose<List<ScreeningRecord>>((ref) async {
  final repo = ref.read(historyRepositoryProvider);
  return repo.getAll();
});

/// Notifier untuk aksi CRUD (hapus 1 data, hapus semua, tambah data)
class HistoryNotifier extends StateNotifier<AsyncValue<List<ScreeningRecord>>> {
  final HistoryRepository _repo;

  HistoryNotifier(this._repo) : super(const AsyncValue.loading()) {
    loadHistory();
  }

  /// Memuat seluruh data dari Hive
  Future<void> loadHistory() async {
    final records = _repo.getAll();
    state = AsyncValue.data(records);
  }

  /// Menambahkan data baru dan memuat ulang list
  Future<void> addRecord(ScreeningRecord record) async {
    await _repo.add(record);
    loadHistory();
  }

  /// Menghapus berdasarkan ID dan refresh state
  Future<void> deleteRecord(String id) async {
    await _repo.deleteById(id);
    loadHistory();
  }

  /// Menghapus semua data history
  Future<void> clearAll() async {
    await _repo.clearAll();
    loadHistory();
  }
}

/// StateNotifierProvider agar UI bisa membaca dan memanggil method di atas
final historyNotifierProvider =
    StateNotifierProvider<HistoryNotifier, AsyncValue<List<ScreeningRecord>>>(
        (ref) {
  final repo = ref.read(historyRepositoryProvider);
  return HistoryNotifier(repo);
});
