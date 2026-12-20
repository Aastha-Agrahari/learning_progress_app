
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:learning_progress_app/main.dart';
import 'package:learning_progress_app/data/api.dart';
import 'package:learning_progress_app/data/storage.dart';
import 'package:learning_progress_app/state/app_state.dart';

void main() {
  testWidgets('Learning Progress app smoke test',
      (WidgetTester tester) async {

    // Initialize app state
    final state = AppState(
      api: MockCourseApi(),
      storage: LocalStorage(),
    );

    await state.init();

    // Launch application
    await tester.pumpWidget(
      LearningApp(state: state),
    );

    await tester.pumpAndSettle();

    // Verify application launches
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
