import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../features/master_data/state/admin_state.dart';
import 'admin_scope.dart';
import 'admin_shell.dart';

class AdminMyPekenApp extends StatefulWidget {
  const AdminMyPekenApp({super.key});

  @override
  State<AdminMyPekenApp> createState() => _AdminMyPekenAppState();
}

class _AdminMyPekenAppState extends State<AdminMyPekenApp> {
  final _state = AdminState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AdminScope(
    state: _state,
    child: MaterialApp(
      title: 'Admin MyPeken',
      debugShowCheckedModeBanner: false,
      theme: buildAdminTheme(),
      home: const AdminShell(),
    ),
  );
}
