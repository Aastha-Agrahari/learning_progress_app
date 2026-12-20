import 'package:flutter/foundation.dart';
import '../data/api.dart';
import '../data/storage.dart';
import '../models/models.dart';

enum LoadStatus { loading, ready, error }

class QuizException implements Exception {
  final String message;
  QuizException(this.message);
  @override
  String toString() => message;
}

class AppState extends ChangeNotifier {
  AppState({required this.api, required this.storage, DateTime Function()? clock})
      : _now = clock ?? DateTime.now;
  final CourseApi api;
  final LocalStorage storage;
  final DateTime Function() _now;

  LoadStatus status = LoadStatus.loading;
  String? error;
  List<Course> courses = [];
  Set<String> completed = {};
  List<QuizAttempt> attempts = [];
  Set<String> activityDays = {};
  Reminder reminder = const Reminder();

  Future<void> init() async {
    final snap = await storage.load();
    completed = snap.completed;
    attempts = snap.attempts;
    activityDays = snap.activityDays;
    reminder = snap.reminder;
    await loadCourses();
  }

  Future<void> loadCourses() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    try {
      courses = await api.fetchCourses();
      status = LoadStatus.ready;
    } catch (_) {
      error = 'Could not load courses. Check your connection and retry.';
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> _persist() => storage.save(Snapshot(completed, attempts, activityDays, reminder));

  static String _day(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _markActivity() => activityDays = {...activityDays, _day(_now())};

  // ---- progress
  double courseProgress(Course c) =>
      c.lessons.isEmpty ? 0 : c.lessons.where((l) => completed.contains(l.id)).length / c.lessons.length;

  double get overallProgress {
    final total = courses.fold<int>(0, (a, c) => a + c.lessons.length);
    if (total == 0) return 0;
    final done = courses.fold<int>(0, (a, c) => a + c.lessons.where((l) => completed.contains(l.id)).length);
    return done / total;
  }

  Future<void> toggleLesson(String lessonId) async {
    completed = completed.contains(lessonId)
        ? ({...completed}..remove(lessonId))
        : {...completed, lessonId};
    if (completed.contains(lessonId)) _markActivity();
    await _persist();
    notifyListeners();
  }

  // ---- quizzes
  /// [answers] maps question index -> chosen option index.
  Future<QuizAttempt> submitQuiz(Course c, Map<int, int> answers) async {
    if (c.quiz.isEmpty) throw QuizException('This course has no quiz.');
    if (answers.length < c.quiz.length) {
      throw QuizException('Answer all ${c.quiz.length} questions before submitting.');
    }
    var score = 0;
    for (var i = 0; i < c.quiz.length; i++) {
      if (answers[i] == c.quiz[i].answer) score++;
    }
    final a = QuizAttempt(c.id, score, c.quiz.length, _now());
    attempts = [...attempts, a];
    _markActivity();
    await _persist();
    notifyListeners();
    return a;
  }

  // ---- performance summary
  double? get averageScore =>
      attempts.isEmpty ? null : attempts.map((a) => a.percent).reduce((a, b) => a + b) / attempts.length;

  double? bestScore(String courseId) {
    final l = attempts.where((a) => a.courseId == courseId).map((a) => a.percent);
    return l.isEmpty ? null : l.reduce((a, b) => a > b ? a : b);
  }

  /// Consecutive days of activity ending today (or yesterday, so the streak isn't lost mid-day).
  int get streak {
    var d = DateTime(_now().year, _now().month, _now().day);
    if (!activityDays.contains(_day(d))) d = d.subtract(const Duration(days: 1));
    var n = 0;
    while (activityDays.contains(_day(d))) {
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  // ---- reminders (in-app; OS notifications are a documented next step)
  Future<void> setReminder(Reminder r) async {
    if (r.hour < 0 || r.hour > 23 || r.minute < 0 || r.minute > 59) {
      throw QuizException('Invalid reminder time.');
    }
    reminder = r;
    await _persist();
    notifyListeners();
  }

  bool get reminderDue {
    if (!reminder.enabled) return false;
    final n = _now();
    final due = DateTime(n.year, n.month, n.day, reminder.hour, reminder.minute);
    return !n.isBefore(due) && !activityDays.contains(_day(n));
  }
}
