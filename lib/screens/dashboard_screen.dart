import 'package:flutter/material.dart';
import '../models/eduspin_models.dart';

class DashboardScreen extends StatelessWidget {
  final List<QuestionSet> sets;
  final void Function(String title, String subTag, String desc) onCreateSet;
  final void Function(String setId) onDeleteSet;
  final void Function(String setId, int targetTabIndex) onSelectSet;

  const DashboardScreen({
    super.key,
    required this.sets,
    required this.onCreateSet,
    required this.onDeleteSet,
    required this.onSelectSet,
  });

  void _openNewSetDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final subTagCtrl = TextEditingController(text: 'Materi Baru');
    final descCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Buat Paket Soal Baru',
          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2E1065)),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Bab / Materi *',
                  hintText: 'Misal: Bab 3: Analisis Data',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: subTagCtrl,
                decoration: const InputDecoration(
                  labelText: 'Label Kategori',
                  hintText: 'Misal: Praktik Spreadsheet',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Singkat',
                  hintText: 'Ringkasan topik pembelajaran...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty) return;
              onCreateSet(
                titleCtrl.text.trim(),
                subTagCtrl.text.trim().isEmpty ? 'Umum' : subTagCtrl.text.trim(),
                descCtrl.text.trim().isEmpty
                    ? 'Paket soal latihan interaktif kelas.'
                    : descCtrl.text.trim(),
              );
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6D28D9),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Simpan & Lanjut Input Soal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalQuestions = sets.fold<int>(0, (sum, s) => sum + s.questions.length);
    final totalPoints = sets.fold<int>(
      0,
      (sum, s) => sum + s.questions.fold<int>(0, (qSum, q) => qSum + q.points),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5B21B6), Color(0xFF7E22CE), Color(0xFF4338CA)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x265B21B6),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBBF24),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 12, color: Color(0xFF2E1065)),
                    SizedBox(width: 4),
                    Text(
                      'BERANDA KELAS INTERAKTIF',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2E1065),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Paket Bab & Bank Soal Anda',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Colors.white),
              ),
              const SizedBox(height: 4),
              const Text(
                'Buat bab baru dan tambahkan soal—setiap perubahan otomatis tersimpan di beranda sesuai akun Anda.',
                style: TextStyle(fontSize: 12, color: Color(0xFFEDE9FE), height: 1.4),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _openNewSetDialog(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFBBF24),
                  foregroundColor: const Color(0xFF2E1065),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.create_new_folder_outlined, size: 18),
                label: const Text('Buat Bab Baru', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Total Bab',
                value: '${sets.length}',
                icon: Icons.menu_book_rounded,
                iconColor: const Color(0xFF7C3AED),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Total Soal',
                value: '$totalQuestions',
                icon: Icons.help_outline_rounded,
                iconColor: const Color(0xFF9333EA),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Total Poin',
                value: '$totalPoints',
                icon: Icons.emoji_events_outlined,
                iconColor: const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (sets.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFC4B5FD), width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FE),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.menu_book_rounded, size: 28, color: Color(0xFF6D28D9)),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Belum Ada Bab Tersimpan',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF2E1065)),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Mulai dengan membuat bab baru, lalu tambahkan minimal 1 soal di Editor. Bab dan soal Anda akan langsung muncul di beranda ini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.45),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _openNewSetDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6D28D9),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.create_new_folder_outlined, size: 16),
                  label: const Text('Buat Bab Pertama', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          )
        else
          ...sets.map((setItem) {
            final setPoints = setItem.questions.fold<int>(0, (sum, q) => sum + q.points);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFDDD6FE)),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => onSelectSet(setItem.id, 1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Wrap(
                            spacing: 6,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDE9FE),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  setItem.subjectTag.isEmpty ? 'MATERI KELAS' : setItem.subjectTag,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF5B21B6),
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  setItem.subTag.isEmpty ? 'Umum' : setItem.subTag,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF78350F),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            onPressed: () => onDeleteSet(setItem.id),
                            icon: const Icon(Icons.delete_outline, color: Color(0xFF94A3B8), size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        setItem.title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF2E1065)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        setItem.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: Color(0xFFEDE9FE)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F3FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${setItem.questions.length} Soal',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF5B21B6)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBEB),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$setPoints Poin',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF92400E)),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => onSelectSet(setItem.id, 1),
                                child: const Text('Soal', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                              ),
                              TextButton(
                                onPressed: () => onSelectSet(setItem.id, 2),
                                child: const Text('Mode', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                              ),
                              ElevatedButton(
                                onPressed: () => onSelectSet(setItem.id, 3),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFBBF24),
                                  foregroundColor: const Color(0xFF2E1065),
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text('Main', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDD6FE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
              Icon(icon, size: 15, color: iconColor),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF2E1065)),
          ),
        ],
      ),
    );
  }
}
