import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class Snapshot {
  final Set<String> completed;
  final List<QuizAttempt> attempts;
  final Set<String> activityDays; // yyyy-mm-dd
  final Reminder reminder;
  const Snapshot(this.completed, this.attempts, this.activityDays, this.reminder);
  static Snapshot empty() => Snapshot({}, [], {}, const Reminder());
}

class LocalStorage {
  static const _key = 'learning_v1';

  Future<Snapshot> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw == null) return Snapshot.empty();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return Snapshot(
        (j['completed'] as List).cast<String>().toSet(),
        [for (final a in j['attempts'] as List) QuizAttempt.fromJson(a as Map<String, dynamic>)],
        (j['days'] as List).cast<String>().toSet(),
        Reminder.fromJson(j['reminder'] as Map<String, dynamic>),
      );
    } catch (_) {
      return Snapshot.empty(); // corrupted data: reset gracefully
    }
  }

  Future<void> save(Snapshot s) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(
        _key,
        jsonEncode({
          'completed': s.completed.toList(),
          'attempts': s.attempts.map((a) => a.toJson()).toList(),
          'days': s.activityDays.toList(),
          'reminder': s.reminder.toJson(),
        }));
  }
}
