import 'package:flutter/material.dart';
import '../features/master_data/state/admin_state.dart';

class AdminScope extends InheritedNotifier<AdminState> {
  const AdminScope({
    super.key,
    required AdminState state,
    required super.child,
  }) : super(notifier: state);

  static AdminState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AdminScope>();
    assert(scope != null, 'AdminScope tidak ditemukan.');
    return scope!.notifier!;
  }
}
