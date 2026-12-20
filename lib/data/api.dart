import '../models/models.dart';

/// Simulated REST backend for the course catalog. Swap for an http/Firebase client.
abstract class CourseApi {
  Future<List<Course>> fetchCourses();
}

class MockCourseApi implements CourseApi {
  MockCourseApi({this.latency = const Duration(milliseconds: 500), this.failNext = false});
  final Duration latency;
  bool failNext;

  static const _json = <Map<String, dynamic>>[
    {
      'id': 'c1', 'title': 'Dart Fundamentals', 'description': 'Syntax, types and null safety.',
      'lessons': [
        {'id': 'c1l1', 'title': 'Variables and types'},
        {'id': 'c1l2', 'title': 'Functions'},
        {'id': 'c1l3', 'title': 'Classes'},
        {'id': 'c1l4', 'title': 'Null safety'},
      ],
      'quiz': [
        {'text': 'Which keyword declares a compile-time constant?', 'options': ['var', 'final', 'const', 'let'], 'answer': 2},
        {'text': 'What does `int?` mean?', 'options': ['Nullable int', 'Final int', 'Large int', 'Static int'], 'answer': 0},
        {'text': 'Dart is...', 'options': ['Dynamically typed only', 'Statically typed with inference', 'Untyped', 'Assembly'], 'answer': 1},
      ],
    },
    {
      'id': 'c2', 'title': 'Flutter Widgets', 'description': 'Build responsive UIs.',
      'lessons': [
        {'id': 'c2l1', 'title': 'Stateless vs Stateful'},
        {'id': 'c2l2', 'title': 'Layout: Row, Column, Stack'},
        {'id': 'c2l3', 'title': 'Responsive design'},
      ],
      'quiz': [
        {'text': 'Which widget rebuilds on setState?', 'options': ['StatelessWidget', 'StatefulWidget', 'Container', 'Text'], 'answer': 1},
        {'text': 'Which lays children horizontally?', 'options': ['Column', 'Row', 'Stack', 'ListView only'], 'answer': 1},
      ],
    },
    {
      'id': 'c3', 'title': 'State Management', 'description': 'Keep UI and data in sync.',
      'lessons': [
        {'id': 'c3l1', 'title': 'ChangeNotifier'},
        {'id': 'c3l2', 'title': 'Separating logic from UI'},
      ],
      'quiz': [
        {'text': 'ChangeNotifier calls listeners via...', 'options': ['notifyListeners()', 'rebuild()', 'refresh()', 'emit()'], 'answer': 0},
      ],
    },
  ];

  @override
  Future<List<Course>> fetchCourses() async {
    await Future<void>.delayed(latency);
    if (failNext) {
      failNext = false;
      throw Exception('Catalog unavailable');
    }
    return _json.map(Course.fromJson).toList();
  }
}
