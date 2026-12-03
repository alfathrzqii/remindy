import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/task_model.dart';
import '../../theme/expressive_tokens.dart';
import 'expressive_motion.dart';

/// Material 3 Expressive Grouped Task Card.
///
/// Uses asymmetrical grouped corner radii (`20dp` outer / `4dp` inner),
/// tonal surface container roles (zero harsh M2 borders), spring-driven
/// completion morphing, and harmonized semantic badges.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.index,
    required this.groupLength,
    required this.now,
    required this.onTap,
    required this.onToggleComplete,
  });

  final TaskModel task;
  final int index;
  final int groupLength;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final expressiveType = ExpressiveTypography.of(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    final isDone = task.isDone;
    final isOverdue = task.isOverdueAt(now);
    final categoryVisual = ExpressiveSemantics.categoryOf(task.category, scheme);
    final priorityVisual = ExpressiveSemantics.priorityOf(task.priority, scheme);
    final radius = ExpressiveGroupedShape.borderRadiusFor(index, groupLength);
    final formattedDeadline = DateFormatter.formatTaskDeadline(
      task.deadline,
      now: now,
    );

    final Color containerColor;
    if (isDone) {
      containerColor = scheme.surfaceContainerLowest;
    } else if (isOverdue) {
      containerColor = Color.alphaBlend(
        scheme.errorContainer.withValues(alpha: 0.34),
        scheme.surfaceContainerLow,
      );
    } else {
      containerColor = scheme.surfaceContainerLow;
    }

    return AnimatedContainer(
      duration: disableMotion ? Duration.zero : Durations.short4,
      curve: Easing.emphasizedDecelerate,
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: radius,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ExpressiveCompletionButton(
                  isDone: isDone,
                  isHighPriority: task.priority == 3 && !isDone,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onToggleComplete();
                  },
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: expressiveType.titleMediumEmphasized
                                  .copyWith(
                                    color: isDone
                                        ? scheme.onSurfaceVariant
                                        : scheme.onSurface,
                                    decoration: isDone
                                        ? TextDecoration.lineThrough
                                        : TextDecoration.none,
                                    decorationColor: scheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                          if (task.isReminderActive && !isDone) ...[
                            const SizedBox(width: 8),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.notifications_active_rounded,
                                size: 16,
                                color: isOverdue
                                    ? scheme.error
                                    : scheme.primary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (task.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          task.description.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaPill(
                            icon: categoryVisual.icon,
                            label: task.category,
                            backgroundColor: isDone
                                ? scheme.surfaceContainerHigh
                                : categoryVisual.container,
                            foregroundColor: isDone
                                ? scheme.onSurfaceVariant
                                : categoryVisual.onContainer,
                          ),
                          _MetaPill(
                            icon: isOverdue
                                ? Icons.warning_amber_rounded
                                : Icons.schedule_rounded,
                            label: formattedDeadline,
                            backgroundColor: isOverdue
                                ? scheme.errorContainer
                                : scheme.surfaceContainerHigh,
                            foregroundColor: isOverdue
                                ? scheme.onErrorContainer
                                : scheme.onSurfaceVariant,
                            tabular: true,
                          ),
                          if (task.priority == 3 && !isDone)
                            _MetaPill(
                              icon: priorityVisual.icon,
                              label: priorityVisual.label,
                              backgroundColor: priorityVisual.container,
                              foregroundColor: priorityVisual.onContainer,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpressiveCompletionButton extends StatelessWidget {
  const _ExpressiveCompletionButton({
    required this.isDone,
    required this.isHighPriority,
    required this.onTap,
  });

  final bool isDone;
  final bool isHighPriority;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      checked: isDone,
      button: true,
      label: isDone ? 'Tandai belum selesai' : 'Tandai selesai',
      child: ExpressivePressScale(
        pressedScale: 0.86,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Center(
              child: ExpressiveSpringBuilder(
                value: isDone ? 1.0 : 0.0,
                spring: Springs.expressiveFastSpatial,
                builder: (context, t, _) {
                  final clamped = t.clamp(0.0, 1.0);
                  final scale = 0.94 + (0.06 * t);
                  return Transform.scale(
                    scale: scale,
                    child: AnimatedContainer(
                      duration:
                          disableMotion ? Duration.zero : Durations.short3,
                      width: 26,
                      height: 26,
                      decoration: isDone
                          ? ShapeDecoration(
                              color: scheme.tertiary,
                              shape: MaterialShapeBorder(
                                shape: MaterialShapes.cookie7Sided,
                              ),
                            )
                          : ShapeDecoration(
                              color: Colors.transparent,
                              shape: CircleBorder(
                                side: BorderSide(
                                  color: isHighPriority
                                      ? scheme.error
                                      : scheme.outline,
                                  width: 2.0,
                                ),
                              ),
                            ),
                      alignment: Alignment.center,
                      child: clamped > 0.2
                          ? Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: scheme.onTertiary.withValues(
                                alpha: clamped,
                              ),
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    this.tabular = false,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final expressiveType = ExpressiveTypography.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: ExpressiveRadius.smallAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: foregroundColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: expressiveType.labelSmallEmphasized.copyWith(
                color: foregroundColor,
                fontFeatures:
                    tabular ? ExpressiveTypography.tabularFigures : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
