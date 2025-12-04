import 'package:hive/hive.dart';
import '../local/screening_record.dart';

/// Repository untuk mengelola data hasil screening menggunakan Hive.
/// Mengikuti prinsip Clean Architecture: data dikelola lewat repository,
/// bukan langsung diakses dari UI.
class HistoryRepository {
  static const String boxName = 'screening_records';

  // Akses langsung ke box Hive
  final Box<ScreeningRecord> box = Hive.box<ScreeningRecord>(boxName);

  /// Mengambil semua riwayat hasil screening.
  /// Data diurutkan dari yang terbaru ke yang paling lama.
  List<ScreeningRecord> getAll() {
    final list = box.values.toList().cast<ScreeningRecord>();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  /// Menambahkan hasil screening baru ke database lokal.
  Future<void> add(ScreeningRecord record) async {
    await box.put(record.id, record); // simpan berdasarkan id unik
  }

  /// Menghapus hasil screening berdasarkan ID.
  Future<void> deleteById(String id) async {
    await box.delete(id);
  }

  /// Menghapus semua data riwayat screening.
  Future<void> clearAll() async {
    await box.clear();
  }

  /// Mengecek apakah ID tertentu sudah ada di database.
  bool exists(String id) {
    return box.containsKey(id);
  }
}
