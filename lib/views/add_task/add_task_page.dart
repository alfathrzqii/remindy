import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/task_model.dart';
import '../../theme/expressive_tokens.dart';
import '../../viewmodels/task_viewmodel.dart';
import '../widgets/expressive_components.dart';
import '../widgets/expressive_motion.dart';

class AddTaskPage extends StatefulWidget {
  const AddTaskPage({
    super.key,
    this.task,
    this.nowProvider,
  });

  final TaskModel? task;
  final DateTime Function()? nowProvider;

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  String _selectedCategory = ExpressiveSemantics.categories.first;
  int _selectedPriority = 2;
  bool _isReminderActive = true;
  bool _isSaving = false;

  bool get _isEditing => widget.task != null;

  DateTime get _now => (widget.nowProvider ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    final initial = widget.task;
    final defaultDeadline = _now.add(const Duration(hours: 2));

    _titleController = TextEditingController(text: initial?.title ?? '');
    _descController = TextEditingController(text: initial?.description ?? '');

    if (initial != null) {
      _selectedDate = initial.deadline;
      _selectedTime = TimeOfDay.fromDateTime(initial.deadline);
      _selectedCategory = initial.category;
      _selectedPriority = initial.priority;
      _isReminderActive = initial.isReminderActive;
    } else {
      _selectedDate = defaultDeadline;
      _selectedTime = TimeOfDay.fromDateTime(defaultDeadline);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = _now;
    final earliestAllowed = _selectedDate.isBefore(now)
        ? DateTime(_selectedDate.year - 1)
        : DateTime(now.year, now.month, now.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: earliestAllowed,
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _applyQuickDateOffset(int daysOffset) {
    HapticFeedback.selectionClick();
    final target = _now.add(Duration(days: daysOffset));
    setState(() {
      _selectedDate = DateTime(target.year, target.month, target.day);
    });
  }

  Future<void> _saveTask() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final deadline = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final task = TaskModel(
      id: widget.task?.id,
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      deadline: deadline,
      category: _selectedCategory,
      priority: _selectedPriority,
      isReminderActive: _isReminderActive,
      isCompleted: widget.task?.isCompleted ?? 0,
    );

    final viewModel = TaskScope.read(context);
    if (_isEditing) {
      await viewModel.updateTask(task);
    } else {
      await viewModel.addTask(task);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final expressiveType = ExpressiveTypography.of(context);
    final now = _now;

    final todayDate = DateTime(now.year, now.month, now.day);
    final selectedDayOnly = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final dayOffset = selectedDayOnly.difference(todayDate).inDays;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        leadingWidth: 64,
        leading: Center(
          child: IconButton.filledTonal(
            onPressed: () => Navigator.of(context).pop(),
            tooltip: 'Kembali',
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isEditing ? 'Edit Tugas' : 'Tugas Baru',
              style: expressiveType.titleLargeEmphasized.copyWith(
                color: scheme.onSurface,
              ),
            ),
            Text(
              _isEditing
                  ? 'Perbarui detail & pengingat tugas'
                  : 'Atur tenggat & pengingat lokal',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: <Widget>[
            // Section 1: Detail Tugas (Expressive container card)
            _SectionLabel(label: 'Detail Tugas', icon: Icons.edit_note_rounded),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: ExpressiveRadius.largeIncreasedAll,
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    style: expressiveType.titleMediumEmphasized.copyWith(
                      color: scheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Nama Tugas',
                      hintText: 'Contoh: Laprak Machine Learning',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? 'Nama tugas wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    minLines: 2,
                    textCapitalization: TextCapitalization.sentences,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Catatan (Opsional)',
                      hintText: 'Tambahkan rincian atau link referensi...',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 24),
                        child: Icon(Icons.notes_rounded),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Section 2: Kategori (M3 Expressive morphing tonal cards)
            _SectionLabel(label: 'Kategori', icon: Icons.category_rounded),
            const SizedBox(height: 8),
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 56,
              ),
              itemCount: ExpressiveSemantics.categories.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final cat = ExpressiveSemantics.categories[index];
                final isSelected = _selectedCategory == cat;
                final visual = ExpressiveSemantics.categoryOf(cat, scheme);
                return _CategoryChoiceTile(
                  label: cat,
                  visual: visual,
                  isSelected: isSelected,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCategory = cat);
                  },
                );
              },
            ),

            const SizedBox(height: 16),

            // Section 3: Prioritas (Strict M3E Connected Button Group)
            _SectionLabel(label: 'Prioritas', icon: Icons.flag_rounded),
            const SizedBox(height: 8),
            ExpressiveConnectedButtonGroup<int>(
              selectedValue: _selectedPriority,
              onSelected: (priority) =>
                  setState(() => _selectedPriority = priority),
              height: 48,
              options: <ConnectedButtonOption<int>>[
                ConnectedButtonOption<int>(
                  value: 1,
                  label: 'Rendah',
                  icon: Icons.keyboard_arrow_down_rounded,
                  selectedContainerColor: scheme.tertiaryContainer,
                  selectedContentColor: scheme.onTertiaryContainer,
                ),
                ConnectedButtonOption<int>(
                  value: 2,
                  label: 'Sedang',
                  icon: Icons.drag_handle_rounded,
                  selectedContainerColor: scheme.secondaryContainer,
                  selectedContentColor: scheme.onSecondaryContainer,
                ),
                ConnectedButtonOption<int>(
                  value: 3,
                  label: 'Tinggi',
                  icon: Icons.keyboard_double_arrow_up_rounded,
                  selectedContainerColor: scheme.errorContainer,
                  selectedContentColor: scheme.onErrorContainer,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Section 4: Tenggat Waktu (Quick picks + Grouped Date/Time split)
            _SectionLabel(
              label: 'Tenggat Waktu',
              icon: Icons.event_available_rounded,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: <Widget>[
                  _QuickDateChip(
                    label: 'Hari ini',
                    isSelected: dayOffset == 0,
                    onTap: () => _applyQuickDateOffset(0),
                  ),
                  const SizedBox(width: 6),
                  _QuickDateChip(
                    label: 'Besok',
                    isSelected: dayOffset == 1,
                    onTap: () => _applyQuickDateOffset(1),
                  ),
                  const SizedBox(width: 6),
                  _QuickDateChip(
                    label: '+3 Hari',
                    isSelected: dayOffset == 3,
                    onTap: () => _applyQuickDateOffset(3),
                  ),
                  const SizedBox(width: 6),
                  _QuickDateChip(
                    label: '+1 Minggu',
                    isSelected: dayOffset == 7,
                    onTap: () => _applyQuickDateOffset(7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 6,
                  child: _DeadlinePickerTile(
                    icon: Icons.calendar_today_rounded,
                    caption: 'Tanggal',
                    value: DateFormatter.formatDateFull(_selectedDate),
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(ExpressiveRadius.largeIncreased),
                      right: Radius.circular(ExpressiveRadius.extraSmall),
                    ),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: ExpressiveSpacing.groupedGap),
                Expanded(
                  flex: 4,
                  child: _DeadlinePickerTile(
                    icon: Icons.schedule_rounded,
                    caption: 'Jam',
                    value: DateFormatter.formatTime(
                      _selectedTime.hour,
                      _selectedTime.minute,
                    ),
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(ExpressiveRadius.extraSmall),
                      right: Radius.circular(ExpressiveRadius.largeIncreased),
                    ),
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Section 5: Pengingat Lokal
            _SectionLabel(
              label: 'Pengingat',
              icon: Icons.notifications_active_rounded,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: ExpressiveRadius.largeIncreasedAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ExpressiveShapeBadge(
                        shape: MaterialShapes.cookie7Sided,
                        color: _isReminderActive
                            ? scheme.primaryContainer
                            : scheme.surfaceContainerHighest,
                        size: 40,
                        child: Icon(
                          _isReminderActive
                              ? Icons.notifications_active_rounded
                              : Icons.notifications_off_rounded,
                          size: 20,
                          color: _isReminderActive
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pengingat Otomatis',
                              style: expressiveType.titleMediumEmphasized
                                  .copyWith(color: scheme.onSurface),
                            ),
                            Text(
                              _isReminderActive
                                  ? 'Notifikasi lokal aktif tanpa internet'
                                  : 'Pengingat dimatikan untuk tugas ini',
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isReminderActive,
                        onChanged: (val) {
                          HapticFeedback.selectionClick();
                          setState(() => _isReminderActive = val);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AnimatedOpacity(
                    duration: Durations.short4,
                    opacity: _isReminderActive ? 1.0 : 0.42,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: const <Widget>[
                        _ReminderScheduleTag(label: 'H-1 Hari'),
                        _ReminderScheduleTag(label: 'H-1 Jam'),
                        _ReminderScheduleTag(label: 'Tepat Deadline'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: scheme.surfaceContainerLow,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.35),
                width: 0.75,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: ExpressivePressScale(
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text('Batal'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 6,
                    child: ExpressivePressScale(
                      enableHaptics: true,
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _saveTask,
                        icon: Icon(
                          _isEditing
                              ? Icons.check_rounded
                              : Icons.save_rounded,
                        ),
                        label: Text(
                          _isEditing ? 'Perbarui Tugas' : 'Simpan Tugas',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: expressiveType.titleSmallEmphasized.copyWith(
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChoiceTile extends StatelessWidget {
  const _CategoryChoiceTile({
    required this.label,
    required this.visual,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final CategoryVisual visual;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final radius = isSelected
        ? ExpressiveRadius.fullAll
        : ExpressiveRadius.largeAll;

    return Semantics(
      selected: isSelected,
      button: true,
      label: label,
      child: ExpressivePressScale(
        pressedScale: 0.96,
        child: AnimatedContainer(
          duration: disableMotion ? Duration.zero : Durations.short4,
          curve: Easing.emphasizedDecelerate,
          decoration: BoxDecoration(
            color: isSelected ? visual.container : scheme.surfaceContainerLow,
            borderRadius: radius,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    ExpressiveShapeBadge(
                      shape: isSelected ? visual.shape : MaterialShapes.circle,
                      color: isSelected
                          ? visual.accent
                          : scheme.surfaceContainerHigh,
                      size: 32,
                      child: Icon(
                        isSelected ? Icons.check_rounded : visual.icon,
                        size: 16,
                        color: isSelected
                            ? scheme.surface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (isSelected
                                ? expressiveType.labelLargeEmphasized
                                : Theme.of(context).textTheme.labelLarge)
                            ?.copyWith(
                              color: isSelected
                                  ? visual.onContainer
                                  : scheme.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickDateChip extends StatelessWidget {
  const _QuickDateChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    return Material(
      color: isSelected
          ? scheme.secondaryContainer
          : scheme.surfaceContainerHigh,
      borderRadius: ExpressiveRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: ExpressiveRadius.fullAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: expressiveType.labelMediumEmphasized.copyWith(
              color: isSelected
                  ? scheme.onSecondaryContainer
                  : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeadlinePickerTile extends StatelessWidget {
  const _DeadlinePickerTile({
    required this.icon,
    required this.caption,
    required this.value,
    required this.borderRadius,
    required this.onTap,
  });

  final IconData icon;
  final String caption;
  final String value;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    return ExpressivePressScale(
      pressedScale: 0.97,
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(icon, size: 20, color: scheme.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        caption,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: expressiveType.titleSmallEmphasized.copyWith(
                          color: scheme.onSurface,
                          fontFeatures: ExpressiveTypography.tabularFigures,
                        ),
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

class _ReminderScheduleTag extends StatelessWidget {
  const _ReminderScheduleTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final expressiveType = ExpressiveTypography.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: ExpressiveRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.alarm_rounded, size: 13, color: scheme.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: expressiveType.labelSmallEmphasized.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
