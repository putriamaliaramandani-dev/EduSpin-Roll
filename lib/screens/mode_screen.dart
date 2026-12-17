import 'package:flutter/material.dart';
import '../models/eduspin_models.dart';

class ModeScreen extends StatelessWidget {
  final QuestionSet activeSet;
  final List<TeamScore> teamScores;
  final String activeTeamId;
  final bool excludePlayed;
  final bool useTimer;
  final VoidCallback onBackToDashboard;
  final ValueChanged<String> onSelectTeam;
  final void Function(String name) onAddTeam;
  final ValueChanged<String> onDeleteTeam;
  final void Function(String teamId, int delta) onUpdateScore;
  final VoidCallback onToggleExcludePlayed;
  final VoidCallback onToggleTimer;
  final ValueChanged<String> onStartArenaMode;

  const ModeScreen({
    super.key,
    required this.activeSet,
    required this.teamScores,
    required this.activeTeamId,
    required this.excludePlayed,
    required this.useTimer,
    required this.onBackToDashboard,
    required this.onSelectTeam,
    required this.onAddTeam,
    required this.onDeleteTeam,
    required this.onUpdateScore,
    required this.onToggleExcludePlayed,
    required this.onToggleTimer,
    required this.onStartArenaMode,
  });

  void _openAddTeamDialog(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Tambah Kelompok / Peserta',
          style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2E1065)),
        ),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'Nama Kelompok / Individu *',
            hintText: 'Misal: Kelompok D atau Nama Siswa',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isEmpty) return;
              onAddTeam(ctrl.text.trim());
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6D28D9),
              foregroundColor: Colors.white,
            ),
            child: const Text('Tambahkan ke Papan Skor'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE0E7FF)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'PAKET AKTIF',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF047857),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD1FAE5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${activeSet.questions.length} Soal',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF065F46),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activeSet.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onBackToDashboard,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF047857),
                ),
                icon: const Icon(Icons.arrow_back, size: 13),
                label: const Text(
                  'Dasbor',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.groups, size: 16, color: Color(0xFF047857)),
                      SizedBox(width: 6),
                      Text(
                        'Papan Skor Kelas Langsung',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openAddTeamDialog(context),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFFECFDF5),
                      foregroundColor: const Color(0xFF047857),
                      side: const BorderSide(color: Color(0xFFA7F3D0)),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    icon: const Icon(Icons.add, size: 13),
                    label: const Text(
                      'Tambah Kelompok/Peserta',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: teamScores.map((t) {
                  final isTurn = t.id == activeTeamId;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onSelectTeam(t.id),
                    child: Container(
                      width: 146,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isTurn ? const Color(0xFFEEF2FF) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isTurn ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
                          width: isTurn ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            isTurn ? '${t.name} ★' : t.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                              color: Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${t.score}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF4338CA),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              InkWell(
                                onTap: () => onUpdateScore(t.id, -5),
                                child: Container(
                                  width: 24,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFCBD5E1)),
                                  ),
                                  child: const Text(
                                    '-',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              InkWell(
                                onTap: () => onUpdateScore(t.id, 10),
                                child: Container(
                                  width: 24,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF047857),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    '+',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              if (teamScores.length > 1) ...[
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => onDeleteTeam(t.id),
                                  child: const Icon(
                                    Icons.close,
                                    size: 14,
                                    color: Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              SwitchListTile(
                activeThumbColor: Colors.white,
                activeTrackColor: const Color(0xFF047857),
                title: const Text(
                  'Hapus soal yang sudah keluar',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
                subtitle: const Text(
                  'Agar soal tidak terulang saat dimainkan di kelas',
                  style: TextStyle(fontSize: 11),
                ),
                value: excludePlayed,
                onChanged: (_) => onToggleExcludePlayed(),
              ),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.schedule, size: 15, color: Color(0xFF4F46E5)),
                        SizedBox(width: 6),
                        Text(
                          'Pengatur Waktu Mundur Soal',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: onToggleTimer,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: useTimer ? const Color(0xFFE0E7FF) : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          useTimer ? 'Waktu 30 dtk: AKTIF' : 'NONAKTIF',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: useTimer ? const Color(0xFF4338CA) : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Mode Babak Ini',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Ketuk untuk memilih mekanisme pengundian soal',
                  style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '3 MODE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF4338CA),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _ModeCard(
          badge: 'RODA KEBERUNTUNGAN',
          badgeBg: const Color(0xFFEEF2FF),
          badgeFg: const Color(0xFF4338CA),
          iconBg: const Color(0xFF4F46E5),
          icon: Icons.refresh,
          title: 'Spin Soal',
          subtitle: 'Putar roda warna-warni untuk mengacak nomor soal di kelas.',
          buttonText: 'Mainkan Spin Soal',
          onTap: () => onStartArenaMode('spin'),
        ),
        _ModeCard(
          badge: 'LEMPAR DADU',
          badgeBg: const Color(0xFFECFDF5),
          badgeFg: const Color(0xFF047857),
          iconBg: const Color(0xFF047857),
          icon: Icons.casino_outlined,
          title: 'Dadu Soal',
          subtitle: 'Kocok dadu virtual untuk menentukan kategori poin soal tantangan.',
          buttonText: 'Mainkan Dadu Soal',
          onTap: () => onStartArenaMode('dice'),
        ),
        _ModeCard(
          badge: 'MYSTERY BOX',
          badgeBg: const Color(0xFFFEF3C7),
          badgeFg: const Color(0xFF92400E),
          iconBg: const Color(0xFFB45309),
          icon: Icons.card_giftcard,
          title: 'Kotak Misteri',
          subtitle: 'Biarkan siswa memilih nomor kotak berhadiah soal secara bergantian.',
          buttonText: 'Mainkan Kotak Misteri',
          onTap: () => onStartArenaMode('box'),
        ),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String badge;
  final Color badgeBg;
  final Color badgeFg;
  final Color iconBg;
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback onTap;

  const _ModeCard({
    required this.badge,
    required this.badgeBg,
    required this.badgeFg,
    required this.iconBg,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: badgeFg),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF047857),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}