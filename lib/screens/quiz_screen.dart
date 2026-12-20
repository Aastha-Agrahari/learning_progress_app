import 'package:flutter/material.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.state, required this.course});
  final AppState state;
  final Course course;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final Map<int, int> _answers = {};
  QuizAttempt? _result;

  Future<void> _submit() async {
    try {
      final r = await widget.state.submitQuiz(widget.course, _answers);
      setState(() => _result = r);
    } on QuizException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.course;
    if (_result != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${_result!.score} / ${_result!.total}',
                style: Theme.of(context).textTheme.displayMedium),
            Text('${_result!.percent.round()}%'),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
          ]),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text('${c.title} quiz')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            for (var i = 0; i < c.quiz.length; i++) ...[
              Text('${i + 1}. ${c.quiz[i].text}', style: Theme.of(context).textTheme.titleMedium),
              RadioGroup<int>(
                groupValue: _answers[i],
                onChanged: (v) => setState(() => _answers[i] = v!),
                child: Column(children: [
                  for (var o = 0; o < c.quiz[i].options.length; o++)
                    RadioListTile<int>(value: o, title: Text(c.quiz[i].options[o])),
                ]),
              ),
            ],
            FilledButton(onPressed: _submit, child: const Text('Submit')),
          ]),
        ),
      ),
    );
  }
}
