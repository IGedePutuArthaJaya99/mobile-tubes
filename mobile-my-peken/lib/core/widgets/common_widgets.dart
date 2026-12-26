import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.pureWhite,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.lightGray),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final lower = status.toLowerCase();
    final (bg, fg, label) = switch (lower) {
      'berhasil' || 'approve' => (
        AppColors.brand.withValues(alpha: 0.14),
        AppColors.brand,
        lower == 'approve' ? 'Disetujui' : 'Berhasil',
      ),
      'pending' || 'hidden' => (
        AppColors.cta.withValues(alpha: 0.18),
        AppColors.pendingText,
        lower == 'hidden' ? 'Hidden' : 'Pending',
      ),
      _ => (
        AppColors.highlight.withValues(alpha: 0.14),
        AppColors.highlight,
        lower == 'reject' ? 'Ditolak' : 'Gagal',
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLines = 1,
    this.readOnly = false,
    this.obscureText = false,
    this.prefixText,
    this.suffixIcon,
    this.inputFormatters,
    this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String? hint, prefixText;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool readOnly;
  final bool obscureText;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: obscureText ? 1 : maxLines,
        readOnly: readOnly,
        obscureText: obscureText,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        validator: validator,
        style: TextStyle(fontSize: 13, color: readOnly ? AppColors.gray : AppColors.black),
        decoration: InputDecoration(
          hintText: hint,
          prefixText: prefixText,
          suffixIcon: suffixIcon,
          fillColor: readOnly
              ? AppColors.lightGray.withValues(alpha: 0.35)
              : AppColors.pureWhite,
        ),
      ),
    ],
  );
}

class LabeledDropdown<T> extends StatelessWidget {
  const LabeledDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      DropdownButtonFormField<T>(
        key: ValueKey(value),
        initialValue: value,
        isExpanded: true,
        items: items,
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ],
  );
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: AppColors.lightGray),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppColors.gray),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}
