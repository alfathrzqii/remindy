import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remindy/main.dart';
import 'package:remindy/theme/expressive_theme.dart';
import 'package:remindy/viewmodels/task_viewmodel.dart';
import 'package:remindy/views/home/home_page.dart';
import 'package:remindy/views/widgets/expressive_components.dart';

import 'test_fakes.dart';

void main() {
  final fixedNow = DateTime(2026, 11, 25, 14, 0);

  Widget buildTestApp({
    required TaskViewModel viewModel,
  }) {
    return TaskScope(
      viewModel: viewModel,
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          return MaterialApp(
            themeMode: viewModel.themeMode,
            theme: RemindyTheme.light(),
            darkTheme: RemindyTheme.dark(),
            home: HomePage(
              checkExactAlarmOnStart: false,
              nowProvider: () => fixedNow,
            ),
          );
        },
      ),
    );
  }

  void configurePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('Home displays M3 Expressive grouped sections, filters, and ShortNavigationBar', (
    tester,
  ) async {
    configurePhoneViewport(tester);
    final vm = TaskViewModel(
      repository: FakeTaskRepository(seedTasks: buildSampleTasks(fixedNow)),
      notificationScheduler: FakeNotificationScheduler(),
      initialTasks: buildSampleTasks(fixedNow),
    );

    await tester.pumpWidget(buildTestApp(viewModel: vm));
    await tester.pumpAndSettle();

    // Header + progress banner + Short Navigation Bar height (64dp)
    expect(find.text('Remindy'), findsOneWidget);
    expect(find.text('Progres Tugas'), findsOneWidget);
    expect(find.byType(ExpressiveShortNavigationBar), findsOneWidget);
    expect(find.byType(ExpressiveWavyLinearProgress), findsOneWidget);

    // Grouped sections for todo tasks
    expect(find.text('Terlewat'), findsOneWidget);
    expect(find.text('Hari Ini'), findsOneWidget);
    expect(find.text('Laprak Machine Learning'), findsOneWidget);

    // Filter to Completed via Connected Button Group
    await tester.tap(find.text('Selesai').first);
    await tester.pumpAndSettle();
    expect(find.text('Tugas 2 Pemrograman Dasar'), findsOneWidget);
    expect(find.text('Laprak Machine Learning'), findsNothing);
  });

  testWidgets('Add Task validates whitespace title and creates new task', (
    tester,
  ) async {
    configurePhoneViewport(tester);
    final repo = FakeTaskRepository();
    final vm = TaskViewModel(
      repository: repo,
      notificationScheduler: FakeNotificationScheduler(),
      initialTasks: const [],
    );

    await tester.pumpWidget(buildTestApp(viewModel: vm));
    await tester.pumpAndSettle();

    // Open AddTaskPage via Extended FAB
    await tester.tap(find.text('Tugas Baru'));
    await tester.pumpAndSettle();
    expect(find.text('Simpan Tugas'), findsOneWidget);

    // Submitting whitespace should fail validation
    await tester.enterText(find.byType(TextFormField).first, '   ');
    await tester.tap(find.text('Simpan Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Nama tugas wajib diisi'), findsOneWidget);

    // Fill valid title, choose Lainnya category, choose Tinggi priority, save
    await tester.enterText(find.byType(TextFormField).first, 'Presentasi RPL');
    await tester.ensureVisible(find.text('Lainnya'));
    await tester.tap(find.text('Lainnya'));
    await tester.ensureVisible(find.text('Tinggi'));
    await tester.tap(find.text('Tinggi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Simpan Tugas'));
    await tester.pumpAndSettle();

    expect(find.text('Presentasi RPL'), findsOneWidget);
    expect(vm.totalCount, 1);
    expect(vm.tasks.first.category, 'Lainnya');
    expect(vm.tasks.first.priority, 3);
  });

  testWidgets('Editing an overdue task opens DatePicker without crashing', (
    tester,
  ) async {
    configurePhoneViewport(tester);
    final tasks = buildSampleTasks(fixedNow);
    final vm = TaskViewModel(
      repository: FakeTaskRepository(seedTasks: tasks),
      notificationScheduler: FakeNotificationScheduler(),
      initialTasks: tasks,
    );

    await tester.pumpWidget(buildTestApp(viewModel: vm));
    await tester.pumpAndSettle();

    // Tap overdue task ("Laprak Machine Learning")
    await tester.tap(find.text('Laprak Machine Learning'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Tugas'), findsOneWidget);

    // Scroll main form ListView to deadline picker and tap date tile
    final mainScrollable = find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Tanggal'),
      200,
      scrollable: mainScrollable,
    );
    await tester.tap(find.text('Tanggal'));
    await tester.pumpAndSettle();

    // DatePicker dialog rendered without asserting firstDate > initialDate!
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets('Stats tab displays Hero Completion, Bento KPIs, Donut Chart, and Lainnya category', (
    tester,
  ) async {
    configurePhoneViewport(tester);
    final tasks = buildSampleTasks(fixedNow);
    final vm = TaskViewModel(
      repository: FakeTaskRepository(seedTasks: tasks),
      notificationScheduler: FakeNotificationScheduler(),
      initialTasks: tasks,
    );

    await tester.pumpWidget(buildTestApp(viewModel: vm));
    await tester.pumpAndSettle();

    // Switch to Stats tab via Short Navigation Bar
    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();

    expect(find.text('TINGKAT PENYELESAIAN'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget); // 3/8 = 37.5% -> 38%
    expect(find.text('Distribusi Kategori'), findsOneWidget);

    // Verify ALL 4 categories (including previously missing Lainnya) appear
    await tester.scrollUntilVisible(
      find.text('Lainnya'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Kuliah'), findsOneWidget);
    expect(find.text('Pribadi'), findsOneWidget);
    expect(find.text('Organisasi'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);

    // FAB is contextually hidden on Stats tab so breakdown stays unobstructed
    expect(find.text('Tugas Baru'), findsNothing);
  });

  testWidgets('Toggling task completion updates progress immediately and theme toggle cycles modes', (
    tester,
  ) async {
    configurePhoneViewport(tester);
    final tasks = buildSampleTasks(fixedNow);
    final vm = TaskViewModel(
      repository: FakeTaskRepository(seedTasks: tasks),
      notificationScheduler: FakeNotificationScheduler(),
      initialTasks: tasks,
    );

    await tester.pumpWidget(buildTestApp(viewModel: vm));
    await tester.pumpAndSettle();

    expect(find.text('38%'), findsOneWidget);

    // Toggle first incomplete task via completion semantic button
    await tester.tap(find.bySemanticsLabel('Tandai selesai').first);
    await tester.pumpAndSettle();

    expect(vm.completedCount, 4);
    expect(find.text('50%'), findsOneWidget);

    // Cycle theme mode: system -> light -> dark
    expect(vm.themeMode, ThemeMode.system);
    await tester.tap(find.byTooltip('Tema: Otomatis'));
    await tester.pumpAndSettle();
    expect(vm.themeMode, ThemeMode.light);

    await tester.tap(find.byTooltip('Tema: Terang'));
    await tester.pumpAndSettle();
    expect(vm.themeMode, ThemeMode.dark);
  });

  testWidgets('RemindyApp smoke test boots cleanly', (tester) async {
    final vm = TaskViewModel(
      repository: FakeTaskRepository(),
      notificationScheduler: FakeNotificationScheduler(),
      initialTasks: const [],
    );

    await tester.pumpWidget(
      RemindyApp(
        viewModel: vm,
        checkExactAlarmOnStart: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tugas'), findsOneWidget);
  });
}
