import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../models/user_address.dart';

class AddressPrimaryBadge extends StatelessWidget {
  const AddressPrimaryBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.lightGray.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(6),
    ),
    child: const Text(
      'Utama',
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.gray,
      ),
    ),
  );
}

class AddressPinpointStatus extends StatelessWidget {
  const AddressPinpointStatus({super.key, required this.hasPinpoint});

  final bool hasPinpoint;

  @override
  Widget build(BuildContext context) {
    final color = hasPinpoint ? AppColors.brand : AppColors.gray;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          hasPinpoint ? Icons.location_on_outlined : Icons.location_off_outlined,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          hasPinpoint ? 'Sudah pinpoint' : 'Belum pinpoint',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

Future<bool> confirmDeleteAddress(BuildContext context, UserAddress address) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus Alamat?'),
      content: Text('Alamat "${address.label}" (${address.recipientName}) akan dihapus.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.highlight),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

class AddressCard extends StatelessWidget {
  const AddressCard({
    super.key,
    required this.address,
    required this.isSelected,
    required this.onSelect,
    required this.onEdit,
    this.onMore,
  });

  final UserAddress address;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? AppColors.brand.withValues(alpha: 0.08)
        : AppColors.pureWhite;
    final borderColor = isSelected ? AppColors.brand : AppColors.lightGray;

    return Material(
      color: bgColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor, width: isSelected ? 1.4 : 1),
      ),
      child: InkWell(
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: AppColors.brand,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                address.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.black,
                                ),
                              ),
                            ),
                            if (address.isPrimary) ...[
                              const SizedBox(width: 8),
                              const AddressPrimaryBadge(),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address.recipientName,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          address.phone,
                          style: const TextStyle(fontSize: 13, color: AppColors.black),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          address.formattedAddress,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.35,
                            color: AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 10),
                        AddressPinpointStatus(hasPinpoint: address.hasPinpoint),
                      ],
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 8),
                    const Padding(
                      padding: EdgeInsets.only(top: 32),
                      child: Icon(Icons.check, color: AppColors.brand, size: 22),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onEdit,
                        child: const Text('Ubah Alamat'),
                      ),
                    ),
                    if (onMore != null) ...[
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 42,
                        height: 42,
                        child: OutlinedButton(
                          onPressed: onMore,
                          style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                          child: const Icon(Icons.more_horiz, size: 20),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
