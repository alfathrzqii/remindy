import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/task_model.dart';
import '../../services/notification_service.dart';
import '../../theme/expressive_tokens.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../add_task/add_task_page.dart';
import '../stats/stats_page.dart';
import '../widgets/expressive_components.dart';
import '../widgets/expressive_motion.dart';
import '../widgets/task_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.checkExactAlarmOnStart = true,
    this.nowProvider,
  });

  final bool checkExactAlarmOnStart;
  final DateTime Function()? nowProvider;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  bool _isFabExtended = true;

  @override
  void initState() {
    super.initState();
    if (widget.checkExactAlarmOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          NotificationService().checkAndroidScheduleExactAlarmPermission(
            context,
          );
        }
      });
    }
  }

  bool _handleScroll(UserScrollNotification notification) {
    if (notification.direction == ScrollDirection.reverse && _isFabExtended) {
      setState(() => _isFabExtended = false);
    } else if (notification.direction == ScrollDirection.forward &&
        !_isFabExtended) {
      setState(() => _isFabExtended = true);
    }
    return false;
  }

  void _openAddTask([TaskModel? task]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddTaskPage(
          task: task,
          nowProvider: widget.nowProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = TaskScope.watch(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = (widget.nowProvider ?? DateTime.now)();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: NotificationListener<UserScrollNotification>(
          onNotification: _handleScroll,
          child: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              _TaskFeedTab(
                now: now,
                onOpenAddTask: _openAddTask,
              ),
              StatsPage(now: now),
            ],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: _selectedIndex == 0
            ? ExpressivePressScale(
                pressedScale: 0.94,
                enableHaptics: true,
                child: FloatingActionButton.extended(
                  onPressed: () => _openAddTask(),
                  isExtended: _isFabExtended,
                  icon: const Icon(Icons.add_rounded, size: 24),
                  label: const Text('Tugas Baru'),
                ),
              )
            : null,
        bottomNavigationBar: ExpressiveShortNavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
              _isFabExtended = true;
            });
          },
          destinations: <ExpressiveNavDestination>[
            ExpressiveNavDestination(
              label: 'Tugas',
              icon: Icons.task_alt_outlined,
              selectedIcon: Icons.task_alt_rounded,
              badgeCount: viewModel.todoCount > 0 ? viewModel.todoCount : null,
            ),
            const ExpressiveNavDestination(
              label: 'Statistik',
              icon: Icons.insights_outlined,
              selectedIcon: Icons.insights_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskFeedTab extends StatelessWidget {
  const _TaskFeedTab({
    required this.now,
    required this.onOpenAddTask,
  });

  final DateTime now;
  final void Function([TaskModel? task]) onOpenAddTask;

  @override
  Widget build(BuildContext context) {
    final viewModel = TaskScope.watch(context);
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    final overdueCount = viewModel.overdueCountAt(now);
    final subtitle = _buildSubtitle(
      todo: viewModel.todoCount,
      total: viewModel.totalCount,
      overdue: overdueCount,
    );

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: <Widget>[
        SliverAppBar(
          pinned: true,
          toolbarHeight: 72,
          titleSpacing: 16,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              ExpressiveShapeBadge(
                shape: MaterialShapes.cookie7Sided,
                color: scheme.primaryContainer,
                size: 42,
                child: Icon(
                  Icons.notifications_active_rounded,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Remindy',
                      style: expressiveType.headlineSmallEmphasized.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: overdueCount > 0
                            ? scheme.error
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _ThemeToggleButton(
                themeMode: viewModel.themeMode,
                onPressed: viewModel.cycleThemeMode,
              ),
            ),
          ],
        ),

        // Hero Progress Overview Strip (shown when tasks exist)
        if (!viewModel.isLoading && viewModel.totalCount > 0)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverToBoxAdapter(
              child: _ProgressHeroBanner(
                completed: viewModel.completedCount,
                total: viewModel.totalCount,
                rate: viewModel.completionRate,
              ),
            ),
          ),

        // Strict M3 Expressive Connected Button Group for Filters
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          sliver: SliverToBoxAdapter(
            child: ExpressiveConnectedButtonGroup<TaskFilter>(
              selectedValue: viewModel.filter,
              onSelected: viewModel.setFilter,
              options: <ConnectedButtonOption<TaskFilter>>[
                ConnectedButtonOption<TaskFilter>(
                  value: TaskFilter.todo,
                  label: 'To-do',
                  count: viewModel.todoCount,
                ),
                ConnectedButtonOption<TaskFilter>(
                  value: TaskFilter.completed,
                  label: 'Selesai',
                  count: viewModel.completedCount,
                ),
                ConnectedButtonOption<TaskFilter>(
                  value: TaskFilter.all,
                  label: 'Semua',
                  count: viewModel.totalCount,
                ),
              ],
            ),
          ),
        ),

        // Main Task List / Loading / Empty State
        if (viewModel.isLoading)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: ExpressiveLoadingIndicator(size: 56),
            ),
          )
        else if (viewModel.filteredTasks.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _ExpressiveEmptyState(
              filter: viewModel.filter,
              totalCount: viewModel.totalCount,
              onCreateTask: () => onOpenAddTask(),
            ),
          )
        else
          ..._buildGroupedTaskSlivers(
            context: context,
            viewModel: viewModel,
            tasks: viewModel.filteredTasks,
          ),

        // Bottom breathing room for Extended FAB
        const SliverToBoxAdapter(child: SizedBox(height: 104)),
      ],
    );
  }

  String _buildSubtitle({
    required int todo,
    required int total,
    required int overdue,
  }) {
    if (total == 0) return 'Kelola tenggat akademik tanpa ribet';
    if (todo == 0) return 'Semua $total tugas telah selesai!';
    if (overdue > 0) return '$todo tugas aktif • $overdue terlewat';
    return '$todo tugas aktif menunggu diselesaikan';
  }

  List<Widget> _buildGroupedTaskSlivers({
    required BuildContext context,
    required TaskViewModel viewModel,
    required List<TaskModel> tasks,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    final overdue = <TaskModel>[];
    final today = <TaskModel>[];
    final upcoming = <TaskModel>[];
    final completed = <TaskModel>[];

    for (final task in tasks) {
      if (task.isDone) {
        completed.add(task);
      } else if (task.isOverdueAt(now)) {
        overdue.add(task);
      } else if (DateFormatter.isSameDay(task.deadline, now)) {
        today.add(task);
      } else {
        upcoming.add(task);
      }
    }

    final groups = <_TaskSectionData>[
      if (overdue.isNotEmpty)
        _TaskSectionData(
          title: 'Terlewat',
          accent: scheme.error,
          tasks: overdue,
        ),
      if (today.isNotEmpty)
        _TaskSectionData(
          title: 'Hari Ini',
          accent: scheme.primary,
          tasks: today,
        ),
      if (upcoming.isNotEmpty)
        _TaskSectionData(
          title: 'Mendatang',
          accent: scheme.secondary,
          tasks: upcoming,
        ),
      if (completed.isNotEmpty)
        _TaskSectionData(
          title: 'Selesai',
          accent: scheme.tertiary,
          tasks: completed,
        ),
    ];

    final slivers = <Widget>[];
    for (final group in groups) {
      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: group.accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  group.title,
                  style: expressiveType.titleSmallEmphasized.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: ExpressiveRadius.fullAll,
                  ),
                  child: Text(
                    '${group.tasks.length}',
                    style: expressiveType.labelSmallEmphasized.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontFeatures: ExpressiveTypography.tabularFigures,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      slivers.add(
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
          sliver: SliverList.separated(
            itemCount: group.tasks.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: ExpressiveSpacing.groupedGap),
            itemBuilder: (context, index) {
              final task = group.tasks[index];
              final radius = ExpressiveGroupedShape.borderRadiusFor(
                index,
                group.tasks.length,
              );
              return Dismissible(
                key: ValueKey<Object>(task.id ?? '${task.title}-$index'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: radius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Hapus',
                        style: expressiveType.labelLargeEmphasized.copyWith(
                          color: scheme.onErrorContainer,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.delete_outline_rounded,
                        color: scheme.onErrorContainer,
                      ),
                    ],
                  ),
                ),
                confirmDismiss: (_) => _confirmDelete(context, task),
                onDismissed: (_) {
                  if (task.id != null) {
                    viewModel.deleteTask(task.id!);
                  }
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text("'${task.title}' dihapus"),
                      ),
                    );
                },
                child: TaskCard(
                  task: task,
                  index: index,
                  groupLength: group.tasks.length,
                  now: now,
                  onTap: () => onOpenAddTask(task),
                  onToggleComplete: () => viewModel.toggleTaskStatus(task),
                ),
              );
            },
          ),
        ),
      );
    }

    return slivers;
  }

  Future<bool?> _confirmDelete(BuildContext context, TaskModel task) {
    final scheme = Theme.of(context).colorScheme;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: ExpressiveShapeBadge(
          shape: MaterialShapes.softBurst,
          color: scheme.errorContainer,
          size: 48,
          child: Icon(
            Icons.delete_outline_rounded,
            color: scheme.onErrorContainer,
          ),
        ),
        title: const Text('Hapus Tugas?'),
        content: Text(
          "Tugas '${task.title}' dan pengingat lokalnya akan dihapus permanen.",
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

class _TaskSectionData {
  const _TaskSectionData({
    required this.title,
    required this.accent,
    required this.tasks,
  });

  final String title;
  final Color accent;
  final List<TaskModel> tasks;
}

class _ProgressHeroBanner extends StatelessWidget {
  const _ProgressHeroBanner({
    required this.completed,
    required this.total,
    required this.rate,
  });

  final int completed;
  final int total;
  final double rate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);
    final percent = (rate * 100).round();

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: ExpressiveRadius.extraLargeAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progres Tugas',
                      style: expressiveType.labelLargeEmphasized.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$completed dari $total selesai',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        fontFeatures: ExpressiveTypography.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: ExpressiveRadius.fullAll,
                ),
                child: Text(
                  '$percent%',
                  style: expressiveType.titleMediumEmphasized.copyWith(
                    color: scheme.onPrimary,
                    fontFeatures: ExpressiveTypography.tabularFigures,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveWavyLinearProgress(
            value: rate,
            activeColor: scheme.primary,
            trackColor: scheme.onPrimaryContainer.withValues(alpha: 0.16),
            height: 12,
            strokeWidth: 4.0,
          ),
        ],
      ),
    );
  }
}

class _ExpressiveEmptyState extends StatelessWidget {
  const _ExpressiveEmptyState({
    required this.filter,
    required this.totalCount,
    required this.onCreateTask,
  });

  final TaskFilter filter;
  final int totalCount;
  final VoidCallback onCreateTask;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    final (IconData icon, RoundedPolygon shape, String title, String subtitle) =
        switch (filter) {
          TaskFilter.todo when totalCount > 0 => (
            Icons.celebration_rounded,
            MaterialShapes.sunny,
            'Semua tugas selesai!',
            'Kerja bagus. Kamu bisa beristirahat atau tambahkan target baru.',
          ),
          TaskFilter.completed => (
            Icons.check_circle_outline_rounded,
            MaterialShapes.clover4Leaf,
            'Belum ada yang selesai',
            'Centang tugas yang sudah tuntas agar progresmu tercatat di sini.',
          ),
          _ => (
            Icons.notifications_none_rounded,
            MaterialShapes.softBurst,
            'Belum ada tugas',
            'Tambahkan tenggat kuliah atau kegiatanmu, Remindy akan mengingatkan tepat waktu.',
          ),
        };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExpressiveShapeBadge(
            shape: shape,
            color: scheme.secondaryContainer,
            size: 88,
            child: Icon(
              icon,
              size: 40,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: expressiveType.headlineSmallEmphasized.copyWith(
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (filter != TaskFilter.completed) ...[
            const SizedBox(height: 24),
            ExpressivePressScale(
              child: FilledButton.tonalIcon(
                onPressed: onCreateTask,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Buat Tugas Pertama'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton({
    required this.themeMode,
    required this.onPressed,
  });

  final ThemeMode themeMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, String tooltip) = switch (themeMode) {
      ThemeMode.system => (Icons.brightness_auto_rounded, 'Tema: Otomatis'),
      ThemeMode.light => (Icons.light_mode_rounded, 'Tema: Terang'),
      ThemeMode.dark => (Icons.dark_mode_rounded, 'Tema: Gelap'),
    };

    return IconButton.filledTonal(
      onPressed: () {
        HapticFeedback.selectionClick();
        onPressed();
      },
      tooltip: tooltip,
      icon: Icon(icon, size: 20),
    );
  }
}
