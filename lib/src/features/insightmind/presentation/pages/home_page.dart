// lib/src/features/insightmind/presentation/pages/home_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/score_provider.dart';
import '../../providers/questionnaire_provider.dart';
import 'screening_page.dart';
import 'result_page.dart';

// 🧩 Tambahan import untuk fitur login/logout
import '../../providers/auth_provider.dart';
import 'login_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    // 🔐 Cek status login saat halaman pertama kali dibuka
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isLoggedIn = ref.read(authProvider);
      if (!isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final answers = ref.watch(answersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('InsightMind - Home'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        centerTitle: false,
        actions: [
          // 🔐 Tombol logout profesional di pojok kanan atas
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Konfirmasi Logout'),
                  content:
                      const Text('Apakah kamu yakin ingin keluar dari akun?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                  );
                }
              }
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'reset') {
                ref.read(questionnaireProvider.notifier).resetAnswers();
                ref.read(answersProvider.notifier).state = [];

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Jawaban berhasil di-reset')),
                );
              } else if (value == 'tools') {
                final list = ref.read(answersProvider);
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Tools'),
                    content: SelectableText('Jawaban saat ini:\n\n$list'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Tutup'),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'reset', child: Text('Reset Jawaban')),
              const PopupMenuItem(value: 'tools', child: Text('Tools')),
            ],
          ),
        ],
      ),

      // BODY tetap sama persis seperti sebelumnya
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.psychology_alt,
                        size: 40,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Selamat datang di InsightMind',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Screening singkat untuk membantu melihat tingkat risiko kesehatan mental.',
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: const Text('Mulai Screening'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.indigo.shade600,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ScreeningPage()),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 12),
            const Text(
              'Latihan Pertemuan 3 - Simulasi Jawaban',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                if (answers.isEmpty) const Text('Belum ada jawaban simulasi'),
                for (int i = 0; i < answers.length; i++)
                  Chip(
                    label: Text('${answers[i]}'),
                    backgroundColor: Colors.indigo.shade50,
                    labelStyle: const TextStyle(color: Colors.indigo),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: answers.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ResultPage()),
                        );
                      },
                child: const Text('Lihat Hasil'),
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        tooltip: 'Tambah jawaban simulasi',
        onPressed: () {
          final newValue = (DateTime.now().millisecondsSinceEpoch % 4).toInt();
          final current = [...ref.read(answersProvider)];
          current.add(newValue);
          ref.read(answersProvider.notifier).state = current;
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
