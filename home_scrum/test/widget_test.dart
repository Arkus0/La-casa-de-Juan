import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:home_scrum/main.dart';
import 'package:home_scrum/providers/tasks_provider.dart';
import 'package:home_scrum/models/task.dart';

void main() {
  testWidgets('HomeScrum app smoke test', (WidgetTester tester) async {
    // Mock SharedPreferences
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const HomeScrumApp());
    await tester.pumpAndSettle();

    // Verify initial state
    expect(find.text('Family Total Points'), findsOneWidget);
    expect(find.text('0 🏆'), findsOneWidget);
    expect(find.text('¡Empieza añadiendo tu primera tarea!'), findsOneWidget);

    // Tap add button
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // Verify Add Task Sheet
    expect(find.text('New Task'), findsOneWidget);

    // Enter task name
    await tester.enterText(find.byType(TextField), 'Test Task');
    await tester.pump();

    // Select 5 points (default is 1)
    await tester.tap(find.text('5'));
    await tester.pump();

    // Tap Add Task button
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    // Verify task is added
    expect(find.text('Test Task'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);

    // Verify points are still 0 (task is not done)
    expect(find.text('0 🏆'), findsOneWidget);

    // Mark task as done
    await tester.tap(find.byType(Checkbox));
    await tester.pump(); // Start animation
    await tester.pump(const Duration(seconds: 2)); // Wait for animation/snackbar

    // Verify points updated
    expect(find.text('5 🏆'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);

    // Verify Snackbar
    expect(find.text('¡Genial! +5 puntos para la familia 🎉'), findsOneWidget);
  });

  test('Task model serialization', () {
    final task = Task(
      id: '123',
      name: 'Test',
      points: 8,
      isDone: true,
      createdAt: DateTime.now(),
    );

    final jsonMap = task.toJson();
    final restoredTask = Task.fromJson(jsonMap);

    expect(restoredTask.id, task.id);
    expect(restoredTask.name, task.name);
    expect(restoredTask.points, task.points);
    expect(restoredTask.isDone, task.isDone);
    expect(restoredTask.createdAt, task.createdAt);
  });
}
