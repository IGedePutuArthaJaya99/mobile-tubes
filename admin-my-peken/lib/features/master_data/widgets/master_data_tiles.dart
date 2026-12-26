import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/managed_store.dart';
import '../models/managed_user.dart';

class UserMasterTile extends StatelessWidget {
  const UserMasterTile({
    super.key,
    required this.user,
    required this.onSuspend,
    required this.onActivate,
    required this.onDelete,
  });

  final ManagedUser user;
  final VoidCallback onSuspend, onActivate, onDelete;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '@${user.username}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(status: user.status),
          ],
        ),
        const SizedBox(height: 4),
        Text('No. WA: ${user.phone}', style: const TextStyle(fontSize: 12, color: AppColors.gray)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: user.isSeller
                        ? AppColors.brand.withValues(alpha: 0.14)
                        : AppColors.cta.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.roleLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: user.isSeller ? AppColors.brand : AppColors.pendingText,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _ModerationButton(
              isSuspended: user.isSuspended,
              suspendLabel: 'Suspend Akun',
              onSuspend: onSuspend,
              onActivate: onActivate,
            ),
            const SizedBox(width: 6),
            _DeleteIconButton(onPressed: onDelete, tooltip: 'Hapus Akun'),
          ],
        ),
        if (user.isSuspended && user.suspendReason.isNotEmpty)
          _SuspendReasonText(until: user.suspendUntil, reason: user.suspendReason),
      ],
    ),
  );
}

class StoreMasterTile extends StatelessWidget {
  const StoreMasterTile({
    super.key,
    required this.store,
    required this.onSuspend,
    required this.onActivate,
    required this.onDelete,
  });

  final ManagedStore store;
  final VoidCallback onSuspend, onActivate, onDelete;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                store.namaToko,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(status: store.status),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Pemilik: @${store.ownerUsername} · ${store.kabupaten}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppColors.gray),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                store.alamatLengkap,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppColors.gray),
              ),
            ),
            const SizedBox(width: 8),
            _ModerationButton(
              isSuspended: store.isSuspended,
              suspendLabel: 'Suspend Toko',
              onSuspend: onSuspend,
              onActivate: onActivate,
            ),
            const SizedBox(width: 6),
            _DeleteIconButton(onPressed: onDelete, tooltip: 'Hapus Toko'),
          ],
        ),
        if (store.isSuspended && store.suspendReason.isNotEmpty)
          _SuspendReasonText(until: store.suspendUntil, reason: store.suspendReason),
      ],
    ),
  );
}

class _DeleteIconButton extends StatelessWidget {
  const _DeleteIconButton({required this.onPressed, required this.tooltip});

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 34,
    height: 34,
    child: IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        foregroundColor: AppColors.highlight,
        side: BorderSide(color: AppColors.highlight.withValues(alpha: 0.45)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: const Icon(Icons.delete_outline, size: 18),
    ),
  );
}

class _ModerationButton extends StatelessWidget {
  const _ModerationButton({
    required this.isSuspended,
    required this.suspendLabel,
    required this.onSuspend,
    required this.onActivate,
  });

  final bool isSuspended;
  final String suspendLabel;
  final VoidCallback onSuspend, onActivate;

  @override
  Widget build(BuildContext context) {
    final color = isSuspended ? AppColors.brand : AppColors.highlight;
    return OutlinedButton(
      onPressed: isSuspended ? onActivate : onSuspend,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      child: Text(isSuspended ? 'Aktifkan' : suspendLabel),
    );
  }
}

class _SuspendReasonText extends StatelessWidget {
  const _SuspendReasonText({required this.until, required this.reason});

  final String until, reason;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Text(
      'Suspend ($until): $reason',
      style: const TextStyle(fontSize: 11, color: AppColors.highlight),
    ),
  );
}
