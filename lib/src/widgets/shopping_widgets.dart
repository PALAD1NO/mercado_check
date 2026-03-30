import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/category_option.dart';
import '../models/shopping_item.dart';
import 'common.dart';

String formatCurrency(String symbol, double value) {
  final formatter = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: '$symbol ',
    decimalDigits: 2,
  );
  return formatter.format(value);
}

class CategoryPill extends StatelessWidget {
  const CategoryPill({
    super.key,
    required this.category,
    this.expanded = false,
    this.onTap,
  });

  final CategoryOption category;
  final bool expanded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          width: expanded ? double.infinity : null,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFDFDFB),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: category.borderColor),
            boxShadow: const [
              BoxShadow(
                color: Color(0x100F170F),
                blurRadius: 18,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: category.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  category.icon,
                  size: 18,
                  color: category.foregroundColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: category.foregroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.unfold_more_rounded,
                size: 18,
                color: category.foregroundColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF0E2),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          color: Color(0xFF617061),
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class PriceStatusBadge extends StatelessWidget {
  const PriceStatusBadge({super.key, required this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    if (status == null) return const SizedBox.shrink();

    late final Color color;
    late final IconData icon;

    switch (status) {
      case 'lower':
        color = const Color(0xFF059669);
        icon = Icons.trending_down_rounded;
        break;
      case 'higher':
        color = const Color(0xFFEF4444);
        icon = Icons.trending_up_rounded;
        break;
      default:
        color = const Color(0xFFF59E0B);
        icon = Icons.remove_rounded;
    }

    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 14, color: color),
    );
  }
}

class ShoppingItemTile extends StatelessWidget {
  const ShoppingItemTile({
    super.key,
    required this.item,
    required this.symbol,
    required this.onEdit,
    required this.onDelete,
    this.status,
    this.trailingTotal,
    this.onTogglePurchased,
  });

  final ShoppingItem item;
  final String symbol;
  final String? status;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool? trailingTotal;
  final VoidCallback? onTogglePurchased;

  @override
  Widget build(BuildContext context) {
    final category = categoryById(item.category);
    final showTotal = trailingTotal ?? item.price > 0;
    final purchasedHighlight = item.isPurchased && onTogglePurchased != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: purchasedHighlight
            ? const Color(0xFFF1F4EA)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: const Border(bottom: BorderSide(color: Color(0xFFE9EDE0))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (onTogglePurchased != null) ...[
            SizedBox(
              width: 40,
              height: 40,
              child: IconButton(
                onPressed: onTogglePurchased,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  item.isPurchased
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                ),
                color: item.isPurchased
                    ? const Color(0xFF1F7A31)
                    : const Color(0xFF99A39A),
              ),
            ),
            const SizedBox(width: 2),
          ],
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: category.backgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: category.borderColor),
            ),
            alignment: Alignment.center,
            child: Icon(
              category.icon,
              size: 20,
              color: category.foregroundColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: item.isPurchased
                              ? const Color(0xFF8A938A)
                              : const Color(0xFF263126),
                          decoration: item.isPurchased
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                    ),
                    if (status != null) ...[
                      const SizedBox(width: 6),
                      PriceStatusBadge(status: status),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.price > 0
                      ? '${item.quantity}x - ${formatCurrency(symbol, item.price)} cada'
                      : '${item.quantity} unidade(s) - ${category.label}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: purchasedHighlight
                        ? const Color(0xFF768076)
                        : const Color(0xFF8A958A),
                    decorationThickness: 1.8,
                  ),
                ),
              ],
            ),
          ),
          if (showTotal) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                formatCurrency(symbol, item.quantity * item.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: purchasedHighlight
                      ? const Color(0xFF405140)
                      : const Color(0xFF344134),
                ),
              ),
            ),
          ],
          const SizedBox(width: 4),
          SizedBox(
            width: 36,
            height: 36,
            child: IconButton(
              onPressed: onEdit,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: const Color(0xFFA8A29E),
            ),
          ),
          SizedBox(
            width: 36,
            height: 36,
            child: IconButton(
              onPressed: onDelete,
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              color: const Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }
}

class ListContainer extends StatelessWidget {
  const ListContainer({
    super.key,
    required this.title,
    required this.count,
    required this.children,
    this.actions,
    this.emptyState,
  });

  final String title;
  final int count;
  final List<Widget> children;
  final Widget? actions;
  final Widget? emptyState;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF354235),
                  ),
                ),
                const SizedBox(width: 8),
                CountBadge(count: count),
                const Spacer(),
                ...?actions == null ? null : [actions!],
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF5F5F4)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: children.isEmpty
                ? (emptyState ??
                      const EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'Nenhum item na lista',
                      ))
                : Column(children: children),
          ),
        ],
      ),
    );
  }
}
