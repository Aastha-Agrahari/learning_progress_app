import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'quiz_screen.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key, required this.state, required this.course});
  final AppState state;
  final Course course;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final best = state.bestScore(course.id);
          return Scaffold(
            appBar: AppBar(title: Text(course.title)),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(children: [
                  for (final l in course.lessons)
                    CheckboxListTile(
                      value: state.completed.contains(l.id),
                      title: Text(l.title),
                      onChanged: (_) => state.toggleLesson(l.id),
                    ),
                  const Divider(),
                  ListTile(
                    title: const Text('Course quiz'),
                    subtitle: Text(best == null
                        ? '${course.quiz.length} questions · not attempted'
                        : 'Best score: ${best.round()}%'),
                    trailing: FilledButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => QuizScreen(state: state, course: course))),
                      child: const Text('Take quiz'),
                    ),
                  ),
                ]),
              ),
            ),
          );
        },
      );
}
