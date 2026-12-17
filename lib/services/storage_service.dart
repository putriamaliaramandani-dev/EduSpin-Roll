import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/eduspin_models.dart';

class StorageService {
  static const String _accountsKey = 'eduspin_registered_accounts_v1';
  static const String _sessionKey = 'eduspin_active_session_v1';

  static String _slug(TeacherSession session) {
    final base = session.normalizedKey;
    return base.replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
  }

  static String _setsKey(TeacherSession session) => 'eduspin_sets_v1_${_slug(session)}';
  static String _scoresKey(TeacherSession session) => 'eduspin_scores_v1_${_slug(session)}';

  static Future<List<TeacherSession>> loadAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_accountsKey);
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType()
          .map((m) => TeacherSession.fromJson(Map<String, dynamic>.from(m)))
          .where((acc) => acc.username.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> registerAccount(TeacherSession newAccount) async {
    final cleanUser = newAccount.username.trim();
    if (cleanUser.isEmpty || newAccount.password.isEmpty) return false;

    final accounts = await loadAccounts();
    final exists = accounts.any(
      (acc) => acc.username.trim().toLowerCase() == cleanUser.toLowerCase(),
    );
    if (exists) return false;

    final normalizedAcc = TeacherSession(
      username: cleanUser,
      password: newAccount.password,
      name: newAccount.name.trim().isEmpty ? cleanUser : newAccount.name.trim(),
    );

    final updated = [...accounts, normalizedAcc];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _accountsKey,
      jsonEncode(updated.map((a) => a.toJson()).toList()),
    );

    // Inisialisasi data awal khusus akun baru (kosong agar tiap akun punya bab sendiri)
    await prefs.setString(_setsKey(normalizedAcc), encodeQuestionSets(const []));
    await prefs.setString(
      _scoresKey(normalizedAcc),
      encodeTeamScores(defaultTeamScores),
    );
    return true;
  }

  static Future<TeacherSession?> loginAccount(String username, String password) async {
    final cleanUser = username.trim().toLowerCase();
    if (cleanUser.isEmpty || password.isEmpty) return null;

    final accounts = await loadAccounts();
    for (final acc in accounts) {
      if (acc.username.trim().toLowerCase() == cleanUser && acc.password == password) {
        return acc;
      }
    }
    return null;
  }

  static Future<void> saveSession(TeacherSession? session) async {
    final prefs = await SharedPreferences.getInstance();
    if (session == null) {
      await prefs.remove(_sessionKey);
      return;
    }
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  static Future<TeacherSession?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final session = TeacherSession.fromJson(Map<String, dynamic>.from(decoded));
      if (session.username.isEmpty) return null;

      // Sinkronkan nama tampilan terbaru dari daftar akun jika ada
      final accounts = await loadAccounts();
      for (final acc in accounts) {
        if (acc.username.trim().toLowerCase() == session.username.trim().toLowerCase()) {
          return acc;
        }
      }
      return session;
    } catch (_) {
      return null;
    }
  }

  static Future<List<QuestionSet>> loadSets(TeacherSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_setsKey(session));
    return decodeQuestionSets(raw);
  }

  static Future<List<TeamScore>> loadScores(TeacherSession session) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_scoresKey(session));
    return decodeTeamScores(raw);
  }

  static Future<void> saveAccountData(
    TeacherSession session,
    List<QuestionSet> sets,
    List<TeamScore> scores,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_setsKey(session), encodeQuestionSets(sets));
    await prefs.setString(_scoresKey(session), encodeTeamScores(scores));
  }
}