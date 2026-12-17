import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/eduspin_models.dart';

const List<Color> _wheelColors = [
  Color(0xFF047857),
  Color(0xFF4F46E5),
  Color(0xFFB45309),
  Color(0xFF7C3AED),
  Color(0xFF0F766E),
  Color(0xFFD97706),
];

class ArenaScreen extends StatefulWidget {
  final QuestionSet activeSet;
  final String arenaMode;
  final ValueChanged<String> onChangeMode;
  final VoidCallback onBackToMode;
  final List<TeamScore> teamScores;
  final String activeTeamId;
  final bool excludePlayed;
  final bool useTimer;
  final List<String> playedQuestionIds;
  final ValueChanged<String> onSelectTeam;
  final void Function(String teamId, int delta) onUpdateScore;
  final VoidCallback onToggleExcludePlayed;
  final ValueChanged<String> onMarkPlayed;
  final VoidCallback onResetPlayed;

  const ArenaScreen({
    super.key,
    required this.activeSet,
    required this.arenaMode,
    required this.onChangeMode,
    required this.onBackToMode,
    required this.teamScores,
    required this.activeTeamId,
    required this.excludePlayed,
    required this.useTimer,
    required this.playedQuestionIds,
    required this.onSelectTeam,
    required this.onUpdateScore,
    required this.onToggleExcludePlayed,
    required this.onMarkPlayed,
    required this.onResetPlayed,
  });

  @override
  State<ArenaScreen> createState() => _ArenaScreenState();
}

class _ArenaScreenState extends State<ArenaScreen> {
  final _rng = Random();
  double _wheelTurns = 0;
  bool _isSpinning = false;
  int? _lastSpinIndex;
  int _diceValue = 5;
  bool _isRollingDice = false;
  int? _selectedBoxIndex;

  List<int> _availableQuestionIndices() {
    final indices = <int>[];
    for (int i = 0; i < widget.activeSet.questions.length; i++) {
      final q = widget.activeSet.questions[i];
      if (!widget.excludePlayed || !widget.playedQuestionIds.contains(q.id)) {
        indices.add(i);
      }
    }
    return indices;
  }

  void _spinWheel() {
    if (_isSpinning || widget.activeSet.questions.isEmpty) return;
    final pool = _availableQuestionIndices();
    if (pool.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua soal pada paket ini sudah diundi. Klik "Reset Posisi" untuk mengulang.'),
        ),
      );
      return;
    }

    final chosen = pool[_rng.nextInt(pool.length)];
    setState(() {
      _isSpinning = true;
      _wheelTurns += 4 + _rng.nextDouble();
    });

    Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() {
        _isSpinning = false;
        _lastSpinIndex = chosen;
      });
      _openQuestionModal(chosen);
    });
  }

  void _rollDice() {
    if (_isRollingDice) return;
    setState(() => _isRollingDice = true);
    int ticks = 0;
    Timer.periodic(const Duration(milliseconds: 80), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _diceValue = _rng.nextInt(6) + 1);
      ticks++;
      if (ticks >= 10) {
        t.cancel();
        setState(() {
          _diceValue = _rng.nextInt(6) + 1;
          _isRollingDice = false;
        });
      }
    });
  }

  void _openDiceQuestion() {
    if (widget.activeSet.questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada soal di paket ini.')),
      );
      return;
    }
    final avail = _availableQuestionIndices();
    final pool = avail.isNotEmpty
        ? avail
        : List.generate(widget.activeSet.questions.length, (i) => i);
    final chosen = pool[_rng.nextInt(pool.length)];
    final bonus = diceCategories[_diceValue - 1].points;
    _openQuestionModal(chosen, customPoints: bonus);
  }

  void _openQuestionModal(int index, {int? customPoints}) {
    if (index < 0 || index >= widget.activeSet.questions.length) return;
    final q = widget.activeSet.questions[index];
    widget.onMarkPlayed(q.id);

    final activeTeam = widget.teamScores.firstWhere(
      (t) => t.id == widget.activeTeamId,
      orElse: () => widget.teamScores.first,
    );

    Timer? timer;
    int? tappedOpt;
    bool revealed = false;
    int timeLeft = q.timeLimit > 0 ? q.timeLimit : 30;
    bool initialized = false;

    showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            if (!initialized) {
              initialized = true;
              if (widget.useTimer) {
                timer = Timer.periodic(const Duration(seconds: 1), (t) {
                  if (revealed || timeLeft <= 0) {
                    t.cancel();
                    return;
                  }
                  setModalState(() => timeLeft--);
                });
              }
            }

            final points = customPoints ?? q.points;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Soal #${index + 1} • ${widget.activeSet.title}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.useTimer ? '${timeLeft}d • $points Poin' : '$points Poin',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF6D28D9),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Giliran ${activeTeam.name}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6D28D9),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(q.question, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    ...List.generate(q.options.length, (i) {
                      final isCorrect = i == q.correctAnswer;
                      final isTapped = tappedOpt == i;
                      Color? fill;
                      if (isTapped && isCorrect) fill = const Color(0xFFD1FAE5);
                      if (isTapped && !isCorrect) fill = const Color(0xFFFEE2E2);
                      if (revealed && isCorrect) fill = const Color(0xFFD1FAE5);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          color: fill,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: ListTile(
                          dense: true,
                          title: Text('${String.fromCharCode(65 + i)}. ${q.options[i]}'),
                          onTap: () => setModalState(() => tappedOpt = i),
                        ),
                      );
                    }),
                    if (revealed || tappedOpt == q.correctAnswer)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: ElevatedButton(
                          onPressed: () {
                            timer?.cancel();
                            widget.onUpdateScore(activeTeam.id, points);
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFBBF24),
                            foregroundColor: const Color(0xFF2E1065),
                          ),
                          child: Text('+ Tambah Skor ($points Poin ke ${activeTeam.name})'),
                        ),
                      ),
                    if (revealed) ...[
                      const SizedBox(height: 10),
                      const Text(
                        'CATATAN GURU',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFD97706),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(q.explanation, style: const TextStyle(fontSize: 12)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => setModalState(() => revealed = !revealed),
                  child: Text(revealed ? 'Tutup Kunci' : 'Kunci & Pembahasan'),
                ),
                ElevatedButton(
                  onPressed: () {
                    timer?.cancel();
                    Navigator.pop(ctx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFBBF24),
                    foregroundColor: const Color(0xFF2E1065),
                  ),
                  child: const Text('Lanjut Putar'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) => timer?.cancel());
  }

  Widget _buildDiceFace(int val) {
    const Map<int, List<int>> dotMap = {
      1: [4],
      2: [0, 8],
      3: [0, 4, 8],
      4: [0, 2, 6, 8],
      5: [0, 2, 4, 6, 8],
      6: [0, 2, 3, 5, 6, 8],
    };
    final active = dotMap[val] ?? [4];

    return Container(
      width: 84,
      height: 84,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF047857)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF6EE7B7), width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x33047857), blurRadius: 12, offset: Offset(0, 6)),
        ],
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemBuilder: (_, idx) => Center(
          child: active.contains(idx)
              ? Container(
                  width: 11,
                  height: 11,
                  decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTeam = widget.teamScores.firstWhere(
      (t) => t.id == widget.activeTeamId,
      orElse: () => widget.teamScores.first,
    );
    final segmentCount = max(1, widget.activeSet.questions.length);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: widget.onBackToMode,
              icon: const Icon(Icons.arrow_back, size: 14),
              label: const Text('Mode'),
            ),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'spin', label: Text('Spin')),
                ButtonSegment(value: 'dice', label: Text('Dadu')),
                ButtonSegment(value: 'box', label: Text('Kotak')),
              ],
              selected: {widget.arenaMode},
              onSelectionChanged: (s) => widget.onChangeMode(s.first),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'PAPAN POIN KELOMPOK',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Giliran: ${activeTeam.name}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4338CA),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: widget.teamScores.map((t) {
                    final selected = t.id == widget.activeTeamId;
                    return Container(
                      width: 122,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFEEF2FF) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? const Color(0xFF6366F1) : const Color(0xFFE2E8F0),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: () => widget.onSelectTeam(t.id),
                        child: Column(
                          children: [
                            Text(
                              selected ? '${t.name} ★' : t.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              '${t.score}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF4338CA),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () => widget.onUpdateScore(t.id, -5),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    child: Text(
                                      '-5',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => widget.onUpdateScore(t.id, 10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF047857),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      '+10',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (widget.arenaMode == 'spin') ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Arena Spin Soal',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      widget.activeSet.title.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF047857),
                      ),
                    ),
                  ],
                ),
              ),
              FilterChip(
                label: Text(
                  widget.excludePlayed ? 'HAPUS TERPILIH AKTIF' : 'MODE BERULANG',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
                ),
                selected: widget.excludePlayed,
                onSelected: (_) => widget.onToggleExcludePlayed(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                const Icon(Icons.arrow_drop_down, size: 32, color: Color(0xFF065F46)),
                SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedRotation(
                        turns: _wheelTurns,
                        duration: const Duration(milliseconds: 1400),
                        curve: Curves.decelerate,
                        child: CustomPaint(
                          size: const Size(220, 220),
                          painter: _SpinWheelPainter(
                            segments: segmentCount,
                            playedIndices: {
                              for (int i = 0; i < widget.activeSet.questions.length; i++)
                                if (widget.excludePlayed &&
                                    widget.playedQuestionIds.contains(widget.activeSet.questions[i].id))
                                  i,
                            },
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 72,
                        height: 72,
                        child: ElevatedButton(
                          onPressed: _spinWheel,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: const CircleBorder(),
                            backgroundColor: const Color(0xFF065F46),
                            foregroundColor: Colors.white,
                          ),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('PUTAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                              Text('RODA', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Ketuk PUTAR RODA untuk undi nomor soal acak.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          if (_lastSpinIndex != null && _lastSpinIndex! < widget.activeSet.questions.length) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                  child: Text(
                    '#${_lastSpinIndex! + 1}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                  ),
                ),
                title: Text(
                  widget.activeSet.questions[_lastSpinIndex!].question,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  'Giliran ${activeTeam.name}',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF047857)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openQuestionModal(_lastSpinIndex ?? 0),
                  child: Text('Buka Soal #${(_lastSpinIndex ?? 0) + 1}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    widget.onResetPlayed();
                    setState(() => _lastSpinIndex = null);
                  },
                  child: const Text('Reset Posisi'),
                ),
              ),
            ],
          ),
        ] else if (widget.arenaMode == 'dice') ...[
          const Text('Arena Dadu Soal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const Text(
            'Kocok dadu virtual untuk menentukan kategori poin soal kelompok aktif.',
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'MEJA DADU VIRTUAL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFB45309),
                      ),
                    ),
                    Text('Peluang 1/6', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDiceFace(_diceValue),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: const Color(0xFF047857),
                        foregroundColor: Colors.white,
                        child: Text('$_diceValue', style: const TextStyle(fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'HASIL KOCOKAN',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF047857),
                            ),
                          ),
                          Text(
                            '${diceCategories[_diceValue - 1].title} (${diceCategories[_diceValue - 1].points} Poin)',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _rollDice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF065F46),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('KOCOK DADU SEKARANG'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: _openDiceQuestion,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text('Buka Soal Kategori Ini (${diceCategories[_diceValue - 1].points} Poin)'),
          ),
        ] else ...[
          const Text(
            'Arena Kotak Misteri',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          Text(
            widget.activeSet.title,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: Color(0xFF4338CA),
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.activeSet.questions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (_, idx) {
              final q = widget.activeSet.questions[idx];
              final isOpened = widget.playedQuestionIds.contains(q.id);
              final isPicked = _selectedBoxIndex == idx && !isOpened;
              final boxColors = [
                const Color(0xFF065F46),
                const Color(0xFF4F46E5),
                const Color(0xFFB45309),
              ];

              if (isOpened) {
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _openQuestionModal(idx),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF2FF),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle, size: 18, color: Color(0xFF059669)),
                        Text(
                          '${idx + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const Text(
                          'TERJAWAB',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF047857),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => setState(() => _selectedBoxIndex = idx),
                child: Container(
                  decoration: BoxDecoration(
                    color: isPicked ? const Color(0xFFB45309) : boxColors[idx % boxColors.length],
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isPicked ? const Color(0xFFFCD34D) : Colors.transparent,
                      width: 3,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isPicked)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          margin: const EdgeInsets.only(bottom: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'TERPILIH',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF78350F),
                            ),
                          ),
                        ),
                      Text(
                        '${idx + 1}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        isPicked ? 'SIAP BUKA' : 'MISTERI',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final targetIdx = _selectedBoxIndex ?? 0;
              _openQuestionModal(targetIdx);
              setState(() => _selectedBoxIndex = null);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF065F46),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text('Buka Kotak & Tampilkan Soal (#${(_selectedBoxIndex ?? 0) + 1})'),
          ),
        ],
      ],
    );
  }
}

class _SpinWheelPainter extends CustomPainter {
  final int segments;
  final Set<int> playedIndices;

  const _SpinWheelPainter({required this.segments, required this.playedIndices});

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final center = Offset(radius, radius);
    final sweep = (2 * pi) / max(1, segments);

    for (int i = 0; i < segments; i++) {
      final start = -pi / 2 + i * sweep;
      final paint = Paint()
        ..color = playedIndices.contains(i)
            ? const Color(0xFFCBD5E1)
            : _wheelColors[i % _wheelColors.length]
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        paint,
      );

      final borderPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        borderPaint,
      );

      final textAngle = start + sweep / 2;
      final labelRadius = radius * 0.65;
      final dx = center.dx + labelRadius * cos(textAngle);
      final dy = center.dy + labelRadius * sin(textAngle);

      final tp = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w900),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(dx - tp.width / 2, dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _SpinWheelPainter oldDelegate) {
    return oldDelegate.segments != segments || oldDelegate.playedIndices != playedIndices;
  }
}