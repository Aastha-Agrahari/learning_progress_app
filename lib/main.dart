import 'package:flutter/material.dart';
import 'data/api.dart';
import 'data/storage.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';

void main() {
  final state = AppState(api: MockCourseApi(), storage: LocalStorage())..init();
  runApp(LearningApp(state: state));
}

class LearningApp extends StatelessWidget {
  const LearningApp({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Learning Progress',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple, useMaterial3: true),
        home: HomeShell(state: state),
      );
}
