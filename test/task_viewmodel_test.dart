import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindy/data/models/task_model.dart';
import 'package:remindy/viewmodels/task_viewmodel.dart';

import 'test_fakes.dart';

void main() {
  group('TaskViewModel', () {
    final now = DateTime(2026, 11, 25, 10, 0);

    test('initializes once, reads DB once, and reschedules active reminders', () async {
      final repo = FakeTaskRepository(
        seedTasks: buildSampleTasks(now),
        seedSettings: const <String, String>{'theme_mode': 'dark'},
      );
      final scheduler = FakeNotificationScheduler();
      final vm = TaskViewModel(repository: repo, notificationScheduler: scheduler);

      await vm.initialize();
      await vm.initialize(); // second call must be a no-op

      expect(repo.readAllCount, 1);
      expect(vm.isLoading, isFalse);
      expect(vm.totalCount, 8);
      expect(vm.todoCount, 5);
      expect(vm.completedCount, 3);
      expect(vm.overdueCountAt(now), 1);
      expect(vm.themeMode, ThemeMode.dark);

      // Give background reschedule microtask time to run
      await Future<void>.delayed(Duration.zero);
      // 4 active tasks have isReminderActive == true
      expect(scheduler.scheduledTasks.length, 4);
    });

    test('filters tasks and caches computed projections', () async {
      final repo = FakeTaskRepository(seedTasks: buildSampleTasks(now));
      final vm = TaskViewModel(
        repository: repo,
        notificationScheduler: FakeNotificationScheduler(),
      );
      await vm.initialize();

      expect(vm.filter, TaskFilter.todo);
      final firstFiltered = vm.filteredTasks;
      expect(firstFiltered.length, 5);
      // Memoized reference equality when state has not changed
      expect(identical(firstFiltered, vm.filteredTasks), isTrue);

      vm.setFilter(TaskFilter.completed);
      expect(vm.filteredTasks.length, 3);

      vm.setFilter(TaskFilter.all);
      expect(vm.filteredTasks.length, 8);

      final stats = vm.getCategoryStats();
      expect(stats['Kuliah'], 3);
      expect(stats['Pribadi'], 2);
      expect(stats['Organisasi'], 2);
      expect(stats['Lainnya'], 1);
    });

    test('add, update, toggle, and delete sync in-memory without full DB reload', () async {
      final repo = FakeTaskRepository(seedTasks: buildSampleTasks(now));
      final scheduler = FakeNotificationScheduler();
      final vm = TaskViewModel(repository: repo, notificationScheduler: scheduler);
      await vm.initialize();
      expect(repo.readAllCount, 1);

      // Add
      final added = TaskModel(
        title: 'Kuis Basis Data',
        description: 'Bab Normalisasi',
        deadline: now.add(const Duration(hours: 5)),
        category: 'Kuliah',
        priority: 3,
        isReminderActive: true,
      );
      await vm.addTask(added);
      expect(vm.totalCount, 9);
      expect(repo.readAllCount, 1); // No redundant full-table re-query!

      // Toggle to completed cancels notifications
      final createdTask = vm.tasks.firstWhere((t) => t.title == 'Kuis Basis Data');
      await vm.toggleTaskStatus(createdTask);
      expect(vm.completedCount, 4);
      expect(scheduler.cancelledTaskIds, contains(createdTask.id));

      // Update task cancels old and reschedules if active
      final reopened = createdTask.copyWith(title: 'Kuis Basis Data Revisi', isCompleted: 0);
      await vm.updateTask(reopened);
      expect(vm.tasks.any((t) => t.title == 'Kuis Basis Data Revisi'), isTrue);

      // Delete removes from list and cancels notifications
      await vm.deleteTask(createdTask.id!);
      expect(vm.totalCount, 8);
      expect(repo.readAllCount, 1);
    });

    test('cycles and persists theme mode via SQLite settings', () async {
      final repo = FakeTaskRepository();
      final vm = TaskViewModel(
        repository: repo,
        notificationScheduler: FakeNotificationScheduler(),
      );
      await vm.initialize();

      expect(vm.themeMode, ThemeMode.system);
      await vm.cycleThemeMode();
      expect(vm.themeMode, ThemeMode.light);
      expect(await repo.readSetting('theme_mode'), 'light');

      await vm.cycleThemeMode();
      expect(vm.themeMode, ThemeMode.dark);
      expect(await repo.readSetting('theme_mode'), 'dark');

      await vm.cycleThemeMode();
      expect(vm.themeMode, ThemeMode.system);
      expect(await repo.readSetting('theme_mode'), 'system');
    });
  });
}
