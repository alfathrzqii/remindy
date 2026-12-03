import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/expressive_tokens.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../widgets/expressive_components.dart';
import '../widgets/expressive_motion.dart';
import '../widgets/productivity_chart.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({
    super.key,
    required this.now,
  });

  final DateTime now;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final viewModel = TaskScope.watch(context);
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    final categoryStats = viewModel.getCategoryStats();
    final total = viewModel.totalCount;
    final completed = viewModel.completedCount;
    final todo = viewModel.todoCount;
    final overdue = viewModel.overdueCountAt(widget.now);
    final rate = viewModel.completionRate;
    final percent = (rate * 100).round();

    // Clear selection if selected category no longer exists.
    final activeSelection =
        _selectedCategory != null && categoryStats.containsKey(_selectedCategory)
            ? _selectedCategory
            : null;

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
                shape: MaterialShapes.sunny,
                color: scheme.tertiaryContainer,
                size: 42,
                child: Icon(
                  Icons.insights_rounded,
                  size: 20,
                  color: scheme.onTertiaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Statistik',
                      style: expressiveType.headlineSmallEmphasized.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      'Pantau ritme & distribusi tugasmu',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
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
              child: IconButton.filledTonal(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  viewModel.cycleThemeMode();
                },
                tooltip: switch (viewModel.themeMode) {
                  ThemeMode.system => 'Tema: Otomatis',
                  ThemeMode.light => 'Tema: Terang',
                  ThemeMode.dark => 'Tema: Gelap',
                },
                icon: Icon(
                  switch (viewModel.themeMode) {
                    ThemeMode.system => Icons.brightness_auto_rounded,
                    ThemeMode.light => Icons.light_mode_rounded,
                    ThemeMode.dark => Icons.dark_mode_rounded,
                  },
                  size: 20,
                ),
              ),
            ),
          ],
        ),

        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverList.list(
            children: <Widget>[
              // 1. Hero Completion Card (32dp extraLargeIncreased M3E radius)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: ExpressiveRadius.extraLargeIncreasedAll,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TINGKAT PENYELESAIAN',
                                style: expressiveType.labelSmallEmphasized
                                    .copyWith(
                                      color: scheme.onPrimaryContainer
                                          .withValues(alpha: 0.78),
                                      letterSpacing: 1.0,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$percent%',
                                style: expressiveType.displayMediumEmphasized
                                    .copyWith(
                                      color: scheme.onPrimaryContainer,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        ExpressiveShapeBadge(
                          shape: MaterialShapes.softBurst,
                          color: scheme.primary,
                          size: 56,
                          child: Icon(
                            percent == 100 && total > 0
                                ? Icons.emoji_events_rounded
                                : Icons.bolt_rounded,
                            size: 28,
                            color: scheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ExpressiveWavyLinearProgress(
                      value: rate,
                      activeColor: scheme.primary,
                      trackColor: scheme.onPrimaryContainer.withValues(
                        alpha: 0.16,
                      ),
                      height: 14,
                      strokeWidth: 4.5,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _motivationalMessage(
                        total: total,
                        completed: completed,
                        overdue: overdue,
                      ),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 2. Expressive Bento KPI Row (3 metrics with M3E polygon badges)
              Row(
                children: [
                  Expanded(
                    child: _BentoStatTile(
                      label: 'To-do',
                      value: '$todo',
                      icon: Icons.pending_actions_rounded,
                      shape: MaterialShapes.sunny,
                      containerColor: scheme.secondaryContainer,
                      contentColor: scheme.onSecondaryContainer,
                      badgeColor: scheme.secondary,
                      onBadgeColor: scheme.onSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BentoStatTile(
                      label: 'Selesai',
                      value: '$completed',
                      icon: Icons.check_rounded,
                      shape: MaterialShapes.clover4Leaf,
                      containerColor: scheme.tertiaryContainer,
                      contentColor: scheme.onTertiaryContainer,
                      badgeColor: scheme.tertiary,
                      onBadgeColor: scheme.onTertiary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _BentoStatTile(
                      label: 'Terlewat',
                      value: '$overdue',
                      icon: Icons.warning_amber_rounded,
                      shape: MaterialShapes.cookie7Sided,
                      containerColor: overdue > 0
                          ? scheme.errorContainer
                          : scheme.surfaceContainerHigh,
                      contentColor: overdue > 0
                          ? scheme.onErrorContainer
                          : scheme.onSurfaceVariant,
                      badgeColor: overdue > 0
                          ? scheme.error
                          : scheme.outline,
                      onBadgeColor: overdue > 0
                          ? scheme.onError
                          : scheme.surface,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 3. Interactive Donut Chart Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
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
                                'Distribusi Kategori',
                                style: expressiveType.titleLargeEmphasized
                                    .copyWith(color: scheme.onSurface),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                categoryStats.isEmpty
                                    ? 'Tambahkan tugas untuk melihat grafik'
                                    : 'Ketuk segmen untuk melihat rincian',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                        if (activeSelection != null)
                          TextButton(
                            onPressed: () =>
                                setState(() => _selectedCategory = null),
                            child: const Text('Reset'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ProductivityChart(
                      dataMap: categoryStats,
                      selectedCategory: activeSelection,
                      onCategorySelected: (cat) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  ],
                ),
              ),

              if (categoryStats.isNotEmpty) ...[
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Rincian per Kategori',
                    style: expressiveType.titleSmallEmphasized.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ..._buildCategoryBreakdownList(
                  context: context,
                  categoryStats: categoryStats,
                  total: total,
                  activeSelection: activeSelection,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCategoryBreakdownList({
    required BuildContext context,
    required Map<String, int> categoryStats,
    required int total,
    required String? activeSelection,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);
    final entries = categoryStats.entries.toList(growable: false);

    final widgets = <Widget>[];
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final visual = ExpressiveSemantics.categoryOf(entry.key, scheme);
      final isSelected = activeSelection == entry.key;
      final share = total == 0 ? 0.0 : entry.value / total;
      final pct = (share * 100).round();

      widgets.add(
        ExpressiveGroupedCard(
          index: i,
          count: entries.length,
          color: isSelected ? visual.container : scheme.surfaceContainerLow,
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              _selectedCategory = isSelected ? null : entry.key;
            });
          },
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              ExpressiveShapeBadge(
                shape: visual.shape,
                color: isSelected ? visual.accent : visual.container,
                size: 40,
                child: Icon(
                  visual.icon,
                  size: 18,
                  color: isSelected ? scheme.surface : visual.onContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: expressiveType.titleMediumEmphasized
                                .copyWith(
                                  color: isSelected
                                      ? visual.onContainer
                                      : scheme.onSurface,
                                ),
                          ),
                        ),
                        Text(
                          '${entry.value} tugas • $pct%',
                          style: expressiveType.labelMediumEmphasized.copyWith(
                            color: isSelected
                                ? visual.onContainer
                                : scheme.onSurfaceVariant,
                            fontFeatures: ExpressiveTypography.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: ExpressiveRadius.fullAll,
                      child: LinearProgressIndicator(
                        value: share,
                        minHeight: 6,
                        color: visual.accent,
                        backgroundColor: isSelected
                            ? visual.onContainer.withValues(alpha: 0.14)
                            : scheme.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      if (i < entries.length - 1) {
        widgets.add(const SizedBox(height: ExpressiveSpacing.groupedGap));
      }
    }
    return widgets;
  }

  String _motivationalMessage({
    required int total,
    required int completed,
    required int overdue,
  }) {
    if (total == 0) {
      return 'Mulai catat tugas pertamamu agar progres produktivitas tercatat di sini.';
    }
    if (completed == total) {
      return 'Luar biasa! Semua $total tugas berhasil kamu selesaikan.';
    }
    if (overdue > 0) {
      return 'Kamu sudah menyelesaikan $completed dari $total tugas. Prioritaskan $overdue tugas yang terlewat ya!';
    }
    return 'Kamu telah menyelesaikan $completed dari $total tugas sejauh ini. Pertahankan ritmemu!';
  }
}

class _BentoStatTile extends StatelessWidget {
  const _BentoStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.shape,
    required this.containerColor,
    required this.contentColor,
    required this.badgeColor,
    required this.onBadgeColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final RoundedPolygon shape;
  final Color containerColor;
  final Color contentColor;
  final Color badgeColor;
  final Color onBadgeColor;

  @override
  Widget build(BuildContext context) {
    final expressiveType = ExpressiveTypography.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: ExpressiveRadius.largeIncreasedAll,
      ),
      child: Column(
        children: [
          ExpressiveShapeBadge(
            shape: shape,
            color: badgeColor,
            size: 40,
            child: Icon(icon, size: 20, color: onBadgeColor),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: expressiveType.headlineMediumEmphasized.copyWith(
              color: contentColor,
              fontFeatures: ExpressiveTypography.tabularFigures,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: expressiveType.labelMediumEmphasized.copyWith(
              color: contentColor.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
