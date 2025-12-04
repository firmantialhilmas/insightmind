// lib/src/features/insightmind/presentation/pages/history_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/history_provider.dart';
import '../../data/local/screening_record.dart';

/// Halaman untuk menampilkan riwayat hasil screening.
/// Data diambil dari Hive melalui Riverpod provider.
class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyState = ref.watch(historyNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Screening'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Hapus Semua',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Konfirmasi'),
                  content: const Text(
                    'Apakah kamu yakin ingin menghapus semua riwayat screening?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref
                    .read(historyNotifierProvider.notifier)
                    .clearAll(); // hapus semua
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Riwayat berhasil dikosongkan')),
                );
              }
            },
          ),
        ],
      ),
      backgroundColor: Colors.indigo.shade50,
      body: historyState.when(
        data: (records) {
          if (records.isEmpty) {
            return const Center(
              child: Text(
                'Belum ada riwayat screening',
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: records.length,
            itemBuilder: (context, index) {
              final ScreeningRecord record = records[index];

              // Warna sesuai risiko
              Color riskColor;
              switch (record.category) {
                case 'Tinggi':
                  riskColor = Colors.redAccent;
                  break;
                case 'Sedang':
                  riskColor = Colors.orangeAccent;
                  break;
                default:
                  riskColor = Colors.green;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: Icon(
                    Icons.assessment_rounded,
                    color: riskColor,
                    size: 32,
                  ),
                  title: Text(
                    'Risiko: ${record.category}',
                    style: TextStyle(
                      color: riskColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    'Skor: ${record.score}   •   ${_formatDate(record.timestamp)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_forever, color: Colors.grey),
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Hapus Data'),
                          content: const Text(
                              'Yakin ingin menghapus hasil screening ini?'),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(c, false),
                                child: const Text('Batal')),
                            TextButton(
                                onPressed: () => Navigator.pop(c, true),
                                child: const Text('Hapus')),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await ref
                            .read(historyNotifierProvider.notifier)
                            .deleteRecord(record.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Data berhasil dihapus')),
                        );
                      }
                    },
                  ),
                  onTap: () {
                    // tampilkan detail jawaban (kalau ada)
                    if (record.answers.isNotEmpty) {
                      showDialog(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('Detail Jawaban'),
                          content: SingleChildScrollView(
                            child: Text(
                              record.answers.entries
                                  .map((e) => '${e.key}: ${e.value}')
                                  .join('\n'),
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(c),
                              child: const Text('Tutup'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Text(
            'Terjadi kesalahan: $err',
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
    );
  }

  /// 🕓 Fungsi kecil untuk menampilkan tanggal yang rapi
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
