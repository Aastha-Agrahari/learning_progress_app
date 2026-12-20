class Question {
  final String text;
  final List<String> options;
  final int answer;
  const Question(this.text, this.options, this.answer);

  factory Question.fromJson(Map<String, dynamic> j) => Question(
      j['text'] as String, (j['options'] as List).cast<String>(), j['answer'] as int);
}

class Lesson {
  final String id, title;
  const Lesson(this.id, this.title);
}

class Course {
  final String id, title, description;
  final List<Lesson> lessons;
  final List<Question> quiz;
  const Course(this.id, this.title, this.description, this.lessons, this.quiz);

  factory Course.fromJson(Map<String, dynamic> j) => Course(
        j['id'] as String,
        j['title'] as String,
        j['description'] as String,
        [for (final l in j['lessons'] as List) Lesson(l['id'] as String, l['title'] as String)],
        [for (final q in j['quiz'] as List) Question.fromJson(q as Map<String, dynamic>)],
      );
}

class QuizAttempt {
  final String courseId;
  final int score, total;
  final DateTime date;
  const QuizAttempt(this.courseId, this.score, this.total, this.date);
  double get percent => total == 0 ? 0 : score / total * 100;

  Map<String, dynamic> toJson() =>
      {'c': courseId, 's': score, 't': total, 'd': date.toIso8601String()};
  factory QuizAttempt.fromJson(Map<String, dynamic> j) => QuizAttempt(
      j['c'] as String, j['s'] as int, j['t'] as int, DateTime.parse(j['d'] as String));
}

class Reminder {
  final bool enabled;
  final int hour, minute;
  const Reminder({this.enabled = false, this.hour = 19, this.minute = 0});
  Map<String, dynamic> toJson() => {'e': enabled, 'h': hour, 'm': minute};
  factory Reminder.fromJson(Map<String, dynamic> j) =>
      Reminder(enabled: j['e'] as bool, hour: j['h'] as int, minute: j['m'] as int);
}
