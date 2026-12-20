import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'course_screen.dart';

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) => Scaffold(
          appBar: AppBar(title: const Text('My courses')),
          body: switch (state.status) {
            LoadStatus.loading => const Center(child: CircularProgressIndicator()),
            LoadStatus.error => Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.cloud_off, size: 48),
                  Text(state.error ?? 'Error'),
                  const SizedBox(height: 8),
                  FilledButton(onPressed: state.loadCourses, child: const Text('Retry')),
                ]),
              ),
            LoadStatus.ready => Column(children: [
                if (state.reminderDue)
                  MaterialBanner(
                    content: const Text('Time to study! You have no activity today yet.'),
                    leading: const Icon(Icons.alarm),
                    actions: const [SizedBox.shrink()],
                  ),
                Expanded(
                  child: LayoutBuilder(builder: (context, c) {
                    final cols = (c.maxWidth / 420).floor().clamp(1, 3);
                    return GridView.count(
                      crossAxisCount: cols,
                      padding: const EdgeInsets.all(12),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: cols == 1 ? 3.2 : 2.6,
                      children: [for (final course in state.courses) _CourseCard(state, course)],
                    );
                  }),
                ),
              ]),
          },
        ),
      );
}

class _CourseCard extends StatelessWidget {
  const _CourseCard(this.state, this.course);
  final AppState state;
  final Course course;
  @override
  Widget build(BuildContext context) {
    final p = state.courseProgress(course);
    return Card(
      child: InkWell(
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => CourseScreen(state: state, course: course))),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.title, style: Theme.of(context).textTheme.titleMedium),
            Text(course.description, maxLines: 1, overflow: TextOverflow.ellipsis),
            const Spacer(),
            LinearProgressIndicator(value: p),
            const SizedBox(height: 4),
            Text('${(p * 100).round()}% complete'),
          ]),
        ),
      ),
    );
  }
}
