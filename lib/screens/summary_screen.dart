import 'package:flutter/material.dart';
import '../state/app_state.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final avg = state.averageScore;
          Widget tile(String label, String value, IconData icon) => Card(
                child: ListTile(leading: Icon(icon), title: Text(value, style: Theme.of(context).textTheme.headlineSmall), subtitle: Text(label)),
              );
          return Scaffold(
            appBar: AppBar(title: const Text('Performance summary')),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  tile('Overall progress', '${(state.overallProgress * 100).round()}%', Icons.trending_up),
                  tile('Average quiz score', avg == null ? 'No attempts yet' : '${avg.round()}%', Icons.quiz),
                  tile('Quizzes taken', '${state.attempts.length}', Icons.fact_check),
                  tile('Study streak', '${state.streak} day(s)', Icons.local_fire_department),
                  const SizedBox(height: 8),
                  Text('By course', style: Theme.of(context).textTheme.titleMedium),
                  for (final c in state.courses)
                    ListTile(
                      title: Text(c.title),
                      subtitle: LinearProgressIndicator(value: state.courseProgress(c)),
                      trailing: Text(state.bestScore(c.id) == null ? '-' : '${state.bestScore(c.id)!.round()}%'),
                    ),
                ]),
              ),
            ),
          );
        },
      );
}
