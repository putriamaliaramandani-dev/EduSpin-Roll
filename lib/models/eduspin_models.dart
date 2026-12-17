import 'dart:convert';

class TeacherSession {
  final String username;
  final String password;
  final String name;

  const TeacherSession({
    required this.username,
    required this.password,
    required this.name,
  });

  String get normalizedKey {
    final clean = username.trim().toLowerCase();
    return clean.isEmpty ? 'default' : clean;
  }

  Map<String, dynamic> toJson() => {
        'username': username.trim(),
        'password': password,
        'name': name.trim().isEmpty ? username.trim() : name.trim(),
      };

  factory TeacherSession.fromJson(Map<String, dynamic> json) {
    final rawUser = (json['username'] ?? '').toString().trim();
    final rawName = (json['name'] ?? '').toString().trim();
    return TeacherSession(
      username: rawUser,
      password: (json['password'] ?? '').toString(),
      name: rawName.isEmpty ? rawUser : rawName,
    );
  }
}

class Question {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String explanation;
  final int points;
  final int timeLimit;

  const Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.points,
    required this.timeLimit,
  });

  Question copyWith({
    String? id,
    String? question,
    List<String>? options,
    int? correctAnswer,
    String? explanation,
    int? points,
    int? timeLimit,
  }) {
    return Question(
      id: id ?? this.id,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      points: points ?? this.points,
      timeLimit: timeLimit ?? this.timeLimit,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'options': options,
        'correctAnswer': correctAnswer,
        'explanation': explanation,
        'points': points,
        'timeLimit': timeLimit,
      };

  factory Question.fromJson(Map<String, dynamic> json) {
    final rawOpts = json['options'];
    final parsedOpts = rawOpts is List
        ? rawOpts.map((e) => e.toString()).toList()
        : const <String>[];
    return Question(
      id: (json['id'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      options: parsedOpts,
      correctAnswer: (json['correctAnswer'] as num?)?.toInt() ?? 0,
      explanation: (json['explanation'] ?? '').toString(),
      points: (json['points'] as num?)?.toInt() ?? 20,
      timeLimit: (json['timeLimit'] as num?)?.toInt() ?? 30,
    );
  }
}

class QuestionSet {
  final String id;
  final String title;
  final String subjectTag;
  final String subTag;
  final String description;
  final List<Question> questions;

  const QuestionSet({
    required this.id,
    required this.title,
    required this.subjectTag,
    required this.subTag,
    required this.description,
    required this.questions,
  });

  QuestionSet copyWith({
    String? id,
    String? title,
    String? subjectTag,
    String? subTag,
    String? description,
    List<Question>? questions,
  }) {
    return QuestionSet(
      id: id ?? this.id,
      title: title ?? this.title,
      subjectTag: subjectTag ?? this.subjectTag,
      subTag: subTag ?? this.subTag,
      description: description ?? this.description,
      questions: questions ?? this.questions,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subjectTag': subjectTag,
        'subTag': subTag,
        'description': description,
        'questions': questions.map((q) => q.toJson()).toList(),
      };

  factory QuestionSet.fromJson(Map<String, dynamic> json) {
    final rawQs = json['questions'];
    final parsedQs = rawQs is List
        ? rawQs
            .whereType()
            .map((m) => Question.fromJson(Map<String, dynamic>.from(m)))
            .toList()
        : const <Question>[];
    return QuestionSet(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subjectTag: (json['subjectTag'] ?? '').toString(),
      subTag: (json['subTag'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      questions: parsedQs,
    );
  }
}

class TeamScore {
  final String id;
  final String name;
  final int score;

  const TeamScore({
    required this.id,
    required this.name,
    required this.score,
  });

  TeamScore copyWith({
    String? id,
    String? name,
    int? score,
  }) {
    return TeamScore(
      id: id ?? this.id,
      name: name ?? this.name,
      score: score ?? this.score,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'score': score,
      };

  factory TeamScore.fromJson(Map<String, dynamic> json) => TeamScore(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        score: (json['score'] as num?)?.toInt() ?? 0,
      );
}

class DiceCategory {
  final int value;
  final String title;
  final int points;

  const DiceCategory({
    required this.value,
    required this.title,
    required this.points,
  });
}

const List<TeamScore> defaultTeamScores = [
  TeamScore(id: 'A', name: 'Kelompok A', score: 0),
  TeamScore(id: 'B', name: 'Kelompok B', score: 0),
  TeamScore(id: 'C', name: 'Kelompok C', score: 0),
];

const List<DiceCategory> diceCategories = [
  DiceCategory(value: 1, title: 'Pemanasan Cepat', points: 10),
  DiceCategory(value: 2, title: 'Konsep Dasar', points: 15),
  DiceCategory(value: 3, title: 'Logika & Analisis', points: 20),
  DiceCategory(value: 4, title: 'Tantangan Kelas', points: 25),
  DiceCategory(value: 5, title: 'Studi Kasus', points: 30),
  DiceCategory(value: 6, title: 'Bonus Jackpot', points: 40),
];

String encodeQuestionSets(List<QuestionSet> sets) =>
    jsonEncode(sets.map((s) => s.toJson()).toList());

List<QuestionSet> decodeQuestionSets(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const [];
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType()
        .map((m) => QuestionSet.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  } catch (_) {
    return const [];
  }
}

String encodeTeamScores(List<TeamScore> scores) =>
    jsonEncode(scores.map((t) => t.toJson()).toList());

List<TeamScore> decodeTeamScores(String? raw) {
  if (raw == null || raw.trim().isEmpty) {
    return List<TeamScore>.from(defaultTeamScores);
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.isEmpty) {
      return List<TeamScore>.from(defaultTeamScores);
    }
    return decoded
        .whereType()
        .map((m) => TeamScore.fromJson(Map<String, dynamic>.from(m)))
        .toList();
  } catch (_) {
    return List<TeamScore>.from(defaultTeamScores);
  }
}