import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/expressive_theme.dart';
import 'viewmodels/task_viewmodel.dart';
import 'views/home/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Enable edge-to-edge rendering immediately with zero blocking I/O before runApp.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  runApp(const RemindyApp());
}

class RemindyApp extends StatefulWidget {
  const RemindyApp({
    super.key,
    this.viewModel,
    this.checkExactAlarmOnStart = true,
  });

  /// Optional injected ViewModel (used in tests and visual audits).
  final TaskViewModel? viewModel;
  final bool checkExactAlarmOnStart;

  @override
  State<RemindyApp> createState() => _RemindyAppState();
}

class _RemindyAppState extends State<RemindyApp> {
  late final TaskViewModel _viewModel;
  late final bool _ownsViewModel;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? TaskViewModel();
    _viewModel.initialize();
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TaskScope(
      viewModel: _viewModel,
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, child) {
          return MaterialApp(
            title: 'Remindy',
            debugShowCheckedModeBanner: false,
            themeMode: _viewModel.themeMode,
            theme: RemindyTheme.light(),
            darkTheme: RemindyTheme.dark(),
            home: child,
          );
        },
        child: HomePage(
          checkExactAlarmOnStart: widget.checkExactAlarmOnStart,
        ),
      ),
    );
  }
}
