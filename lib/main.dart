import 'package:flutter/material.dart';
import 'models/eduspin_models.dart';
import 'services/storage_service.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/editor_screen.dart';
import 'screens/mode_screen.dart';
import 'screens/arena_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EduSpinFlutterApp());
}

class EduSpinFlutterApp extends StatelessWidget {
  const EduSpinFlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduSpin & Roll',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6D28D9),
          secondary: const Color(0xFFF59E0B),
        ),
        useMaterial3: true,
      ),
      home: const EduSpinShell(),
    );
  }
}

class EduSpinShell extends StatefulWidget {
  const EduSpinShell({super.key});

  @override
  State<EduSpinShell> createState() => _EduSpinShellState();
}

class _EduSpinShellState extends State<EduSpinShell> {
  TeacherSession? _teacher;
  int _tabIndex = 0;
  String _arenaMode = 'spin';

  List<QuestionSet> _sets = [];
  String _selectedSetId = '';
  List<TeamScore> _teamScores = List<TeamScore>.from(defaultTeamScores);
  String _activeTeamId = 'A';

  bool _excludePlayed = true;
  bool _useTimer = true;
  List<String> _playedIds = [];

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final saved = await StorageService.loadSession();
    if (saved != null && mounted) {
      await _onLogin(saved);
    }
  }

  Future<void> _onLogin(TeacherSession session) async {
    final loadedSets = await StorageService.loadSets(session);
    final loadedScores = await StorageService.loadScores(session);
    if (!mounted) return;
    setState(() {
      _teacher = session;
      _tabIndex = 0;
      _sets = loadedSets;
      _selectedSetId = loadedSets.isNotEmpty ? loadedSets.first.id : '';
      _teamScores = loadedScores;
      _activeTeamId = loadedScores.isNotEmpty ? loadedScores.first.id : 'A';
      _playedIds = [];
    });
  }

  Future<void> _logout() async {
    await StorageService.saveSession(null);
    if (!mounted) return;
    setState(() {
      _teacher = null;
      _tabIndex = 0;
      _sets = [];
      _selectedSetId = '';
      _playedIds = [];
    });
  }

  Future<void> _persist() async {
    final t = _teacher;
    if (t == null) return;
    await StorageService.saveAccountData(t, _sets, _teamScores);
  }

  QuestionSet get _activeSet {
    if (_sets.isEmpty) {
      return const QuestionSet(
        id: 'empty-set',
        title: 'Belum Ada Paket Bab',
        subjectTag: '',
        subTag: '',
        description: '',
        questions: [],
      );
    }
    return _sets.firstWhere(
      (s) => s.id == _selectedSetId,
      orElse: () => _sets.first,
    );
  }

  String get _teacherInitials {
    final rawName = _teacher?.name ?? '';
    final rawUser = _teacher?.username ?? '';
    final source = (rawName.trim().isNotEmpty ? rawName : rawUser).trim();
    if (source.isEmpty) return 'GR';
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    final initials = parts.map((p) => p[0]).join().toUpperCase();
    if (initials.isEmpty) return 'GR';
    return initials.length > 2 ? initials.substring(0, 2) : initials;
  }

  void _openProfileDialog() {
    final t = _teacher;
    if (t == null) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Informasi Akun', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF6D28D9),
              child: Text(
                _teacherInitials,
                style: const TextStyle(
                  color: Color(0xFFFCD34D),
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(t.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text('@${t.username}', style: const TextStyle(fontSize: 12, color: Color(0xFF6D28D9))),
            const SizedBox(height: 12),
            const Divider(),
            _InfoRow(label: 'Username', value: t.username),
            _InfoRow(label: 'Nama Tampilan', value: t.name),
            const _InfoRow(label: 'Penyimpanan Data', value: 'Terikat Akun'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6D28D9),
              foregroundColor: Colors.white,
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _createSet(String title, String subTag, String desc) {
    final created = QuestionSet(
      id: 'set-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subjectTag: 'INFORMATIKA • MTS',
      subTag: subTag,
      description: desc,
      questions: const [],
    );
    setState(() {
      _sets = [..._sets, created];
      _selectedSetId = created.id;
      _playedIds = [];
      _tabIndex = 1;
    });
    _persist();
  }

  void _deleteSet(String setId) {
    final filtered = _sets.where((s) => s.id != setId).toList();
    setState(() {
      _sets = filtered;
      if (_selectedSetId == setId) {
        _selectedSetId = filtered.isNotEmpty ? filtered.first.id : '';
      }
    });
    _persist();
  }

  void _saveQuestion(Question data, String? editingId) {
    final targetId = _sets.any((s) => s.id == _selectedSetId)
        ? _selectedSetId
        : (_sets.isNotEmpty ? _sets.first.id : '');
    if (targetId.isEmpty) return;

    setState(() {
      _sets = _sets.map((s) {
        if (s.id != targetId) return s;
        if (editingId != null) {
          return s.copyWith(
            questions: s.questions.map((q) => q.id == editingId ? data : q).toList(),
          );
        }
        return s.copyWith(questions: [...s.questions, data]);
      }).toList();
    });
    _persist();
  }

  void _deleteQuestion(String qId) {
    final targetId = _sets.any((s) => s.id == _selectedSetId)
        ? _selectedSetId
        : (_sets.isNotEmpty ? _sets.first.id : '');
    if (targetId.isEmpty) return;

    setState(() {
      _sets = _sets.map((s) {
        if (s.id != targetId) return s;
        return s.copyWith(questions: s.questions.where((q) => q.id != qId).toList());
      }).toList();
    });
    _persist();
  }

  void _updateScore(String teamId, int delta) {
    setState(() {
      _teamScores = _teamScores.map((t) {
        if (t.id != teamId) return t;
        final nextScore = (t.score + delta) < 0 ? 0 : (t.score + delta);
        return t.copyWith(score: nextScore);
      }).toList();
    });
    _persist();
  }

  void _addTeam(String name) {
    setState(() {
      _teamScores = [
        ..._teamScores,
        TeamScore(id: 'team-${DateTime.now().millisecondsSinceEpoch}', name: name, score: 0),
      ];
    });
    _persist();
  }

  void _deleteTeam(String teamId) {
    if (_teamScores.length <= 1) return;
    final next = _teamScores.where((t) => t.id != teamId).toList();
    setState(() {
      _teamScores = next;
      if (_activeTeamId == teamId) _activeTeamId = next.first.id;
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    if (_teacher == null) {
      return LoginScreen(onLoginSuccess: _onLogin);
    }

    final pages = [
      DashboardScreen(
        sets: _sets,
        onCreateSet: _createSet,
        onDeleteSet: _deleteSet,
        onSelectSet: (id, tabIdx) {
          setState(() {
            if (_selectedSetId != id) {
              _selectedSetId = id;
              _playedIds = [];
            }
            _tabIndex = tabIdx;
          });
        },
      ),
      EditorScreen(
        sets: _sets,
        activeSet: _activeSet,
        onSelectSet: (id) => setState(() => _selectedSetId = id),
        onBackToDashboard: () => setState(() => _tabIndex = 0),
        onSaveQuestion: _saveQuestion,
        onDeleteQuestion: _deleteQuestion,
      ),
      ModeScreen(
        activeSet: _activeSet,
        teamScores: _teamScores,
        activeTeamId: _activeTeamId,
        excludePlayed: _excludePlayed,
        useTimer: _useTimer,
        onBackToDashboard: () => setState(() => _tabIndex = 0),
        onSelectTeam: (id) => setState(() => _activeTeamId = id),
        onAddTeam: _addTeam,
        onDeleteTeam: _deleteTeam,
        onUpdateScore: _updateScore,
        onToggleExcludePlayed: () => setState(() => _excludePlayed = !_excludePlayed),
        onToggleTimer: () => setState(() => _useTimer = !_useTimer),
        onStartArenaMode: (mode) => setState(() {
          _arenaMode = mode;
          _tabIndex = 3;
        }),
      ),
      ArenaScreen(
        activeSet: _activeSet,
        arenaMode: _arenaMode,
        onChangeMode: (m) => setState(() => _arenaMode = m),
        onBackToMode: () => setState(() => _tabIndex = 2),
        teamScores: _teamScores,
        activeTeamId: _activeTeamId,
        excludePlayed: _excludePlayed,
        useTimer: _useTimer,
        playedQuestionIds: _playedIds,
        onSelectTeam: (id) => setState(() => _activeTeamId = id),
        onUpdateScore: _updateScore,
        onToggleExcludePlayed: () => setState(() => _excludePlayed = !_excludePlayed),
        onMarkPlayed: (qId) {
          if (!_playedIds.contains(qId)) {
            setState(() => _playedIds = [..._playedIds, qId]);
          }
        },
        onResetPlayed: () => setState(() => _playedIds = []),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5B21B6),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/logo-eduspin.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 34,
                  height: 34,
                  color: const Color(0xFF6D28D9),
                  child: const Icon(Icons.casino_rounded, size: 18, color: Color(0xFFFCD34D)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text.rich(
              TextSpan(
                text: 'EduSpin ',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                children: [
                  TextSpan(
                    text: '&',
                    style: TextStyle(color: Color(0xFFFCD34D)),
                  ),
                  TextSpan(text: ' Roll'),
                ],
              ),
            ),
          ],
        ),
        actions: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _openProfileDialog,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFFFBBF24),
                child: Text(
                  _teacherInitials,
                  style: const TextStyle(
                    color: Color(0xFF2E1065),
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ),
          IconButton(onPressed: _logout, tooltip: 'Keluar Sesi', icon: const Icon(Icons.logout)),
        ],
      ),
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (idx) => setState(() => _tabIndex = idx),
        selectedItemColor: const Color(0xFF6D28D9),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dasbor'),
          BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: 'Editor'),
          BottomNavigationBarItem(icon: Icon(Icons.sports_esports), label: 'Mode'),
          BottomNavigationBarItem(icon: Icon(Icons.casino), label: 'Arena Utama'),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
