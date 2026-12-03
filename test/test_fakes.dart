import 'package:remindy/data/database/database_helper.dart';
import 'package:remindy/data/models/task_model.dart';
import 'package:remindy/services/notification_service.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({
    List<TaskModel>? seedTasks,
    Map<String, String>? seedSettings,
  }) : _tasks = List<TaskModel>.of(seedTasks ?? const <TaskModel>[]),
       _settings = Map<String, String>.of(seedSettings ?? const <String, String>{}) {
    var maxId = 0;
    for (final task in _tasks) {
      if ((task.id ?? 0) > maxId) maxId = task.id!;
    }
    _nextId = maxId + 1;
  }

  final List<TaskModel> _tasks;
  final Map<String, String> _settings;
  int _nextId = 1;

  int readAllCount = 0;

  @override
  Future<int> createTask(TaskModel task) async {
    final id = task.id ?? _nextId++;
    _tasks.add(task.copyWith(id: id));
    return id;
  }

  @override
  Future<List<TaskModel>> readAllTasks() async {
    readAllCount++;
    return List<TaskModel>.of(_tasks);
  }

  @override
  Future<int> updateTask(TaskModel task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx == -1) return 0;
    _tasks[idx] = task;
    return 1;
  }

  @override
  Future<int> deleteTask(int id) async {
    final before = _tasks.length;
    _tasks.removeWhere((t) => t.id == id);
    return before - _tasks.length;
  }

  @override
  Future<String?> readSetting(String key) async => _settings[key];

  @override
  Future<void> writeSetting(String key, String value) async {
    _settings[key] = value;
  }
}

class FakeNotificationScheduler implements TaskNotificationScheduler {
  int initCount = 0;
  final List<TaskModel> scheduledTasks = <TaskModel>[];
  final List<int> cancelledTaskIds = <int>[];
  int cancelAllCount = 0;

  @override
  Future<void> ensureInitialized() async {
    initCount++;
  }

  @override
  Future<void> scheduleTaskNotification(TaskModel task) async {
    if (!task.isReminderActive || task.isDone) return;
    scheduledTasks.add(task);
  }

  @override
  Future<void> cancelNotification(int taskId) async {
    cancelledTaskIds.add(taskId);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
  }
}

/// Sample tasks aligned with realistic Indonesian university student workloads.
List<TaskModel> buildSampleTasks(DateTime now) {
  return <TaskModel>[
    TaskModel(
      id: 1,
      title: 'Laprak Machine Learning',
      description: 'Evaluasi confusion matrix & kurva ROC di Colab',
      deadline: now.subtract(const Duration(hours: 3)),
      category: 'Kuliah',
      priority: 3,
      isReminderActive: true,
      isCompleted: 0,
    ),
    TaskModel(
      id: 2,
      title: 'Tugas 3 Analisis Regresi',
      description: 'Kerjakan soal nomor 1–5 menggunakan RStudio',
      deadline: DateTime(now.year, now.month, now.day, 22, 0),
      category: 'Kuliah',
      priority: 3,
      isReminderActive: true,
      isCompleted: 0,
    ),
    TaskModel(
      id: 3,
      title: 'Rapat Koordinasi Seminar',
      description: 'Finalisasi rundown & surat undangan pembicara',
      deadline: DateTime(now.year, now.month, now.day, 19, 30),
      category: 'Organisasi',
      priority: 2,
      isReminderActive: true,
      isCompleted: 0,
    ),
    TaskModel(
      id: 4,
      title: 'Belanja kebutuhan bulanan',
      description: 'Beras, kopi, dan perlengkapan mandi',
      deadline: now.add(const Duration(days: 1, hours: 2)),
      category: 'Pribadi',
      priority: 1,
      isReminderActive: false,
      isCompleted: 0,
    ),
    TaskModel(
      id: 5,
      title: 'Perpanjang buku perpustakaan',
      description: 'Clean Architecture & Refactoring UI',
      deadline: now.add(const Duration(days: 3)),
      category: 'Lainnya',
      priority: 2,
      isReminderActive: true,
      isCompleted: 0,
    ),
    TaskModel(
      id: 6,
      title: 'Tugas 2 Pemrograman Dasar',
      description: 'Implementasi linked list di C++',
      deadline: now.subtract(const Duration(days: 1)),
      category: 'Kuliah',
      priority: 2,
      isReminderActive: true,
      isCompleted: 1,
    ),
    TaskModel(
      id: 7,
      title: 'Bersihkan kamar kos',
      description: 'Rapikan meja belajar dan ganti seprai',
      deadline: now.subtract(const Duration(days: 2)),
      category: 'Pribadi',
      priority: 1,
      isReminderActive: false,
      isCompleted: 1,
    ),
    TaskModel(
      id: 8,
      title: 'Buat laporan kegiatan himpunan',
      description: 'Lampirkan nota pengeluaran & dokumentasi',
      deadline: now.subtract(const Duration(days: 1, hours: 5)),
      category: 'Organisasi',
      priority: 2,
      isReminderActive: true,
      isCompleted: 1,
    ),
  ];
}
