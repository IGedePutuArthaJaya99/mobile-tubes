import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'app_scope.dart';
import 'main_shell.dart';

class MyPekenApp extends StatefulWidget {
  const MyPekenApp({super.key});

  @override
  State<MyPekenApp> createState() => _MyPekenAppState();
}

class _MyPekenAppState extends State<MyPekenApp> {
  final AppControllers _controllers = AppControllers();

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controllers: _controllers,
      child: MaterialApp(
        title: 'MyPeken',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const MainShell(),
      ),
    );
  }
}
