// lib/src/features/insightmind/presentation/pages/result_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/score_provider.dart';

// 🧩 Tambahan import untuk penyimpanan lokal (Hive)
import 'package:uuid/uuid.dart';
import '../../data/local/screening_record.dart';
import '../../providers/history_provider.dart';

// 🧩 Tambahan import untuk halaman riwayat
import 'history_page.dart';

class ResultPage extends ConsumerWidget {
  const ResultPage({super.key});

  // 🧠 Warna sesuai level risiko
  Color _riskColor(String risk) {
    switch (risk) {
      case 'Tinggi':
        return Colors.red;
      case 'Sedang':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  // 🧠 Icon sesuai level risiko
  IconData _riskIcon(String risk) {
    switch (risk) {
      case 'Tinggi':
        return Icons.warning_rounded;
      case 'Sedang':
        return Icons.info_rounded;
      default:
        return Icons.check_circle_rounded;
    }
  }

  // ✨ Fungsi autosave hasil screening ke Hive
  Future<void> _autoSaveResult(
    BuildContext context,
    WidgetRef ref,
    num score,
    String riskLevel,
  ) async {
    try {
      // Buat ID unik untuk setiap hasil screening
      final id = const Uuid().v4();

      // Buat objek hasil screening (model Hive)
      final record = ScreeningRecord(
        id: id,
        timestamp: DateTime.now(),
        score: score,
        category: riskLevel,
        answers: {}, // kalau ingin menyimpan jawaban bisa diisi nanti
      );

      // Simpan ke Hive melalui provider
      await ref.read(historyNotifierProvider.notifier).addRecord(record);

      // Tampilkan notifikasi sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Hasil berhasil disimpan ke riwayat'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Tampilkan pesan error (jika ada)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('⚠️ Gagal menyimpan hasil: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(resultProvider);
    final score = result.score;
    final risk = result.riskLevel;

    final color = _riskColor(risk);

    // 🧩 Flag agar autosave hanya dilakukan sekali
    // ignore: unused_local_variable
    bool _isSaved = false;

    // Jalankan autosave (sekali saat halaman dibangun)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_isSaved) {
        _isSaved = true;
        await _autoSaveResult(context, ref, score, risk);
      }
    });

    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      appBar: AppBar(
        title: const Text('Hasil Screening'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          // 🧭 Tombol untuk membuka halaman riwayat
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Lihat Riwayat',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HistoryPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      _riskIcon(risk),
                      size: 60,
                      color: color,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Level Risiko Kamu:',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 20,
                      ),
                      child: Text(
                        risk,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Skor Total: $score',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Hasil screening ini bukan diagnosis medis.\n'
                      'Jika kamu merasa membutuhkan bantuan profesional,\n'
                      'silakan konsultasi pada ahli terkait.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.replay),
                label: const Text('Ulangi Screening'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
