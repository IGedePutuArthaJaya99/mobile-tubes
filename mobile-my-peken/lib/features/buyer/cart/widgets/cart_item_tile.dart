import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/product_thumb.dart';
import '../models/cart_item.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    this.editable = false,
    this.onIncrease,
    this.onDecrease,
    this.onRemove,
  });

  final CartItem item;
  final bool editable;
  final VoidCallback? onIncrease, onDecrease, onRemove;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProductThumb(
            path: item.thumbnail,
            memoryBytes: item.thumbnailBytes,
            width: 64,
            height: 64,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                if (item.variantName != null)
                  Text(item.variantName!, style: const TextStyle(fontSize: 11, color: AppColors.gray)),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(item.unitPrice),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.brand, fontSize: 13),
                ),
                const SizedBox(height: 6),
                if (editable)
                  Row(
                    children: [
                      _QtyBtn(icon: Icons.remove, onTap: onDecrease),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      _QtyBtn(icon: Icons.add, onTap: onIncrease),
                      const Spacer(),
                      IconButton(
                        onPressed: onRemove,
                        icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.highlight),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  )
                else
                  Text(
                    '${item.qty}x · ${formatRupiah(item.subtotal)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.gray),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QtyBtn extends StatelessWidget {
  const _QtyBtn({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.lightGray),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 15, color: AppColors.black),
    ),
  );
}
