import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database/database_helper.dart';
import '../data/models/task_model.dart';
import '../services/notification_service.dart';

enum TaskFilter { todo, completed, all }

/// Lightweight, memoized MVVM ViewModel for Remindy.
///
/// Optimizations over v1.1:
/// - Single SQLite read on cold start (no duplicate query between
///   reschedule and initial fetch).
/// - In-memory sorted list synchronization on add/update/delete/toggle
///   (zero full-table reloads or loading-spinner flashes).
/// - Cached derived projections (filtered list, counts, category stats)
///   invalidated only when tasks or filter change.
/// - Persists theme mode directly in SQLite `app_settings` (eliminating
///   the `shared_preferences` dependency).
class TaskViewModel extends ChangeNotifier {
  TaskViewModel({
    TaskRepository? repository,
    TaskNotificationScheduler? notificationScheduler,
    List<TaskModel>? initialTasks,
    ThemeMode initialThemeMode = ThemeMode.system,
  }) : _repository = repository ?? DatabaseHelper.instance,
       _scheduler = notificationScheduler ?? NotificationService(),
       _themeMode = initialThemeMode {
    if (initialTasks != null) {
      _tasks = List<TaskModel>.of(initialTasks)..sort(_compareTasks);
      _isLoading = false;
      _hasInitialized = true;
    }
  }

  static const String _themeSettingKey = 'theme_mode';

  final TaskRepository _repository;
  final TaskNotificationScheduler _scheduler;

  List<TaskModel> _tasks = <TaskModel>[];
  bool _isLoading = true;
  bool _hasInitialized = false;
  TaskFilter _filter = TaskFilter.todo;
  ThemeMode _themeMode;

  // Cached projections (invalidated on state mutation)
  UnmodifiableListView<TaskModel>? _cachedFiltered;
  int? _cachedCompletedCount;
  int? _cachedTodoCount;
  Map<String, int>? _cachedCategoryStats;

  List<TaskModel> get tasks => UnmodifiableListView<TaskModel>(_tasks);
  bool get isLoading => _isLoading;
  TaskFilter get filter => _filter;
  ThemeMode get themeMode => _themeMode;

  int get totalCount => _tasks.length;

  int get completedCount {
    return _cachedCompletedCount ??= _tasks.where((t) => t.isDone).length;
  }

  int get todoCount {
    return _cachedTodoCount ??= _tasks.length - completedCount;
  }

  int overdueCountAt(DateTime now) {
    var count = 0;
    for (final task in _tasks) {
      if (task.isOverdueAt(now)) count++;
    }
    return count;
  }

  double get completionRate =>
      _tasks.isEmpty ? 0.0 : completedCount / _tasks.length;

  List<TaskModel> get filteredTasks {
    final cached = _cachedFiltered;
    if (cached != null) return cached;

    final Iterable<TaskModel> filtered = switch (_filter) {
      TaskFilter.todo => _tasks.where((t) => !t.isDone),
      TaskFilter.completed => _tasks.where((t) => t.isDone),
      TaskFilter.all => _tasks,
    };
    return _cachedFiltered = UnmodifiableListView<TaskModel>(
      filtered.toList(growable: false),
    );
  }

  /// Returns category task counts sorted descending by count.
  Map<String, int> getCategoryStats() {
    final cached = _cachedCategoryStats;
    if (cached != null) return cached;

    if (_tasks.isEmpty) {
      return _cachedCategoryStats = const <String, int>{};
    }

    final counts = <String, int>{};
    for (final task in _tasks) {
      counts[task.category] = (counts[task.category] ?? 0) + 1;
    }

    final sortedEntries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return _cachedCategoryStats = UnmodifiableMapView<String, int>(
      Map<String, int>.fromEntries(sortedEntries),
    );
  }

  void _invalidateTaskCaches() {
    _cachedFiltered = null;
    _cachedCompletedCount = null;
    _cachedTodoCount = null;
    _cachedCategoryStats = null;
  }

  static int _compareTasks(TaskModel a, TaskModel b) {
    final byDate = a.deadline.compareTo(b.deadline);
    if (byDate != 0) return byDate;
    return b.priority.compareTo(a.priority);
  }

  /// Loads persisted theme mode & tasks once, renders immediately, and then
  /// reschedules active future notifications asynchronously in the background.
  Future<void> initialize() async {
    if (_hasInitialized) return;
    _hasInitialized = true;

    try {
      final results = await Future.wait<dynamic>(<Future<dynamic>>[
        _repository.readAllTasks(),
        _repository.readSetting(_themeSettingKey),
      ]);

      final loadedTasks = results[0] as List<TaskModel>;
      final savedTheme = results[1] as String?;

      _tasks = List<TaskModel>.of(loadedTasks)..sort(_compareTasks);
      if (savedTheme != null) {
        _themeMode = _parseThemeMode(savedTheme);
      }
      _invalidateTaskCaches();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error initializing TaskViewModel: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    // Background notification sync after UI is already painted.
    _rescheduleActiveInBackground(List<TaskModel>.of(_tasks));
  }

  Future<void> _rescheduleActiveInBackground(List<TaskModel> snapshot) async {
    try {
      await _scheduler.ensureInitialized();
      for (final task in snapshot) {
        if (!task.isDone && task.isReminderActive) {
          await _scheduler.scheduleTaskNotification(task);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error rescheduling notifications: $e');
      }
    }
  }

  void setFilter(TaskFilter nextFilter) {
    if (_filter == nextFilter) return;
    _filter = nextFilter;
    _cachedFiltered = null;
    notifyListeners();
  }

  Future<void> cycleThemeMode() async {
    final nextMode = switch (_themeMode) {
      ThemeMode.system => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
    };
    _themeMode = nextMode;
    notifyListeners();
    try {
      await _repository.writeSetting(_themeSettingKey, nextMode.name);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error saving theme mode: $e');
      }
    }
  }

  Future<void> addTask(TaskModel task) async {
    final id = await _repository.createTask(task);
    final created = task.copyWith(id: id);

    _tasks.add(created);
    _tasks.sort(_compareTasks);
    _invalidateTaskCaches();
    notifyListeners();

    await _scheduler.scheduleTaskNotification(created);
  }

  Future<void> updateTask(TaskModel task) async {
    await _repository.updateTask(task);

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      _tasks.sort(_compareTasks);
      _invalidateTaskCaches();
      notifyListeners();
    }

    if (task.id != null) {
      await _scheduler.cancelNotification(task.id!);
      await _scheduler.scheduleTaskNotification(task);
    }
  }

  Future<void> deleteTask(int id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasks.removeAt(index);
      _invalidateTaskCaches();
      notifyListeners();
    }

    await _repository.deleteTask(id);
    await _scheduler.cancelNotification(id);
  }

  Future<void> toggleTaskStatus(TaskModel task) async {
    final updated = task.copyWith(isCompleted: task.isDone ? 0 : 1);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = updated;
      _invalidateTaskCaches();
      notifyListeners();
    }

    await _repository.updateTask(updated);

    if (updated.isDone) {
      if (task.id != null) {
        await _scheduler.cancelNotification(task.id!);
      }
    } else {
      await _scheduler.scheduleTaskNotification(updated);
    }
  }

  static ThemeMode _parseThemeMode(String raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}

/// Zero-dependency [InheritedNotifier] scope exposing [TaskViewModel] cleanly
/// without requiring the external `provider` package.
class TaskScope extends InheritedNotifier<TaskViewModel> {
  const TaskScope({
    super.key,
    required TaskViewModel viewModel,
    required super.child,
  }) : super(notifier: viewModel);

  /// Subscribes the calling widget to [TaskViewModel] updates.
  static TaskViewModel watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TaskScope>();
    assert(scope != null, 'No TaskScope found in widget tree');
    return scope!.notifier!;
  }

  /// Reads [TaskViewModel] without subscribing to rebuilds (for event handlers).
  static TaskViewModel read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<TaskScope>();
    assert(scope != null, 'No TaskScope found in widget tree');
    return scope!.notifier!;
  }
}
