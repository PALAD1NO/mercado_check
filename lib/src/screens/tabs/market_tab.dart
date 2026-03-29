import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_option.dart';
import '../../models/shopping_item.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/item_editor.dart';
import '../../widgets/selectors.dart';
import '../../widgets/shopping_widgets.dart';

enum MarketSortMode { added, alpha }

class MarketTab extends StatefulWidget {
  const MarketTab({super.key});

  @override
  State<MarketTab> createState() => _MarketTabState();
}

class _MarketTabState extends State<MarketTab> {
  final _limitController = TextEditingController();
  var _sortMode = MarketSortMode.added;
  var _groupByCategory = false;
  final Map<String, bool> _expandedCategories = {};

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    final indexedItems = appState.items.asMap().entries.toList();
    if (_sortMode == MarketSortMode.alpha) {
      indexedItems.sort(
        (a, b) => a.value.name.toLowerCase().compareTo(b.value.name.toLowerCase()),
      );
    }
    final groupedItems = _buildGroupedItems(indexedItems);

    final percent = appState.limit > 0
        ? (appState.total / appState.limit).clamp(0, 1).toDouble()
        : 0.0;
    final overBudget = appState.limit > 0 && appState.total > appState.limit;
    final nearBudget = appState.limit > 0 && percent > 0.8 && !overBudget;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const SectionHeader(
            title: 'No Mercado',
            subtitle: 'Registre precos enquanto compra',
            trailing: CountrySelector(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: _BudgetLimitCard(
                    currencySymbol: appState.currencySymbol,
                    limit: appState.limit,
                    total: appState.total,
                    remaining: appState.remaining,
                    percent: percent,
                    overBudget: overBudget,
                    nearBudget: nearBudget,
                    onTap: () => _showLimitDialog(context, appState.limit),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: _AddItemCard(
                    onTap: () => _handleAdd(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ListContainer(
                  title: 'Itens',
                  count: appState.items.length,
                  actions: Wrap(
                    spacing: 6,
                    children: [
                      _MarketSortChip(
                        label: 'A-Z',
                        selected: _sortMode == MarketSortMode.alpha,
                        onTap: () => setState(() {
                          _sortMode = _sortMode == MarketSortMode.alpha
                              ? MarketSortMode.added
                              : MarketSortMode.alpha;
                        }),
                      ),
                      _MarketSortChip(
                        label: 'Agrupar',
                        selected: _groupByCategory,
                        onTap: () => setState(() {
                          _groupByCategory = !_groupByCategory;
                        }),
                      ),
                    ],
                  ),
                  emptyState: const EmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Lista vazia',
                  ),
                  children: [
                    if (_groupByCategory)
                      for (final group in groupedItems) ...[
                        _MarketCategoryGroupHeader(
                          category: group.category,
                          count: group.entries.length,
                          expanded: _isCategoryExpanded(group.category.id),
                          onTap: () => setState(() {
                            _expandedCategories[group.category.id] =
                                !_isCategoryExpanded(group.category.id);
                          }),
                        ),
                        if (_isCategoryExpanded(group.category.id))
                          for (final entry in group.entries)
                            ShoppingItemTile(
                              item: entry.value,
                              symbol: appState.currencySymbol,
                              status: appState.comparePrice(
                                entry.value.name,
                                entry.value.price,
                              ),
                              onTogglePurchased: () => context
                                  .read<AppState>()
                                  .toggleItemPurchased(entry.key),
                              onEdit: () => _editItem(context, entry.key, entry.value),
                              onDelete: () => context.read<AppState>().removeItem(
                                    entry.key,
                                  ),
                            ),
                      ]
                    else
                      for (final entry in indexedItems)
                        ShoppingItemTile(
                          item: entry.value,
                          symbol: appState.currencySymbol,
                          status:
                              appState.comparePrice(entry.value.name, entry.value.price),
                          onTogglePurchased: () => context
                              .read<AppState>()
                              .toggleItemPurchased(entry.key),
                          onEdit: () => _editItem(context, entry.key, entry.value),
                          onDelete: () => context.read<AppState>().removeItem(
                                entry.key,
                              ),
                        ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF059669),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    onPressed: appState.items.isEmpty
                        ? null
                        : () => _finishPurchase(context),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Finalizar Compra'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAdd(BuildContext context) async {
    final created = await showItemEditor(
      context,
      showPrice: true,
    );
    if (created != null && context.mounted) {
      await context.read<AppState>().addItem(created);
    }
  }

  Future<void> _editItem(
    BuildContext context,
    int index,
    ShoppingItem item,
  ) async {
    final edited = await showItemEditor(
      context,
      item: item,
      showPrice: true,
    );
    if (edited != null && context.mounted) {
      await context.read<AppState>().updateItem(index, edited);
    }
  }

  Future<void> _finishPurchase(BuildContext context) async {
    final marketController = TextEditingController();

    final marketName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFFCFBF9),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Finalizar Compra',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: marketController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Mercado',
                    hintText: 'Ex: Continente, Pingo Doce...',
                  ),
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      Navigator.of(context).pop(value.trim());
                    }
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                        ),
                        onPressed: () {
                          if (marketController.text.trim().isNotEmpty) {
                            Navigator.of(context)
                                .pop(marketController.text.trim());
                          }
                        },
                        child: const Text('Salvar Compra'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (marketName == null || !context.mounted) return;

    await context.read<AppState>().finishPurchase(marketName);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Compra finalizada com sucesso!')),
      );
    }
  }

  Future<void> _showLimitDialog(BuildContext context, double currentLimit) async {
    final initialValue = currentLimit > 0 ? currentLimit.toStringAsFixed(2) : '';
    _limitController.value = TextEditingValue(
      text: initialValue,
      selection: TextSelection.collapsed(offset: initialValue.length),
    );

    final newLimit = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Definir limite'),
          content: TextField(
            controller: _limitController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Valor limite',
              hintText: 'Ex: 250,00',
              prefixText: '${context.read<AppState>().currencySymbol} ',
            ),
            onSubmitted: (value) {
              Navigator.of(dialogContext).pop(
                double.tryParse(value.replaceAll(',', '.')) ?? 0,
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(
                  double.tryParse(
                        _limitController.text.replaceAll(',', '.'),
                      ) ??
                      0,
                );
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );

    if (newLimit != null && context.mounted) {
      await context.read<AppState>().setLimit(newLimit);
    }
  }

  bool _isCategoryExpanded(String categoryId) {
    return _expandedCategories[categoryId] ?? true;
  }

  List<_MarketGroupedEntries> _buildGroupedItems(
    List<MapEntry<int, ShoppingItem>> indexedItems,
  ) {
    final groups = <String, List<MapEntry<int, ShoppingItem>>>{};
    for (final entry in indexedItems) {
      groups.putIfAbsent(entry.value.category, () => []).add(entry);
    }

    final result = groups.entries
        .map(
          (entry) => _MarketGroupedEntries(
            category: categoryById(entry.key),
            entries: entry.value,
          ),
        )
        .toList()
      ..sort((a, b) => a.category.label.compareTo(b.category.label));

    return result;
  }
}

class _BudgetLimitCard extends StatelessWidget {
  const _BudgetLimitCard({
    required this.currencySymbol,
    required this.limit,
    required this.total,
    required this.remaining,
    required this.percent,
    required this.overBudget,
    required this.nearBudget,
    required this.onTap,
  });

  final String currencySymbol;
  final double limit;
  final double total;
  final double remaining;
  final double percent;
  final bool overBudget;
  final bool nearBudget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = overBudget
        ? const Color(0xFFDC2626)
        : nearBudget
            ? const Color(0xFFF59E0B)
            : const Color(0xFF16A34A);
    final backgroundColor = Color.lerp(Colors.white, statusColor, 0.18)!;
    final borderColor = Color.lerp(statusColor, Colors.white, 0.2)!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor, width: 1.4),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.account_balance_wallet_rounded,
                size: 28,
                color: statusColor,
              ),
              const Spacer(),
              const Text(
                'Total',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                formatCurrency(currencySymbol, total),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1C1917),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                limit > 0
                    ? 'Limite: ${formatCurrency(currencySymbol, limit)}'
                    : 'Toque para definir o limite',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF44403C),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                limit <= 0
                    ? 'Sem limite definido'
                    : overBudget
                        ? 'Excedeu ${formatCurrency(currencySymbol, total - limit)}'
                        : 'Restam ${formatCurrency(currencySymbol, remaining)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
              if (limit > 0) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: percent,
                    backgroundColor: Colors.white.withValues(alpha: 0.7),
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AddItemCard extends StatelessWidget {
  const _AddItemCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFFFDE8CC),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFF59E0B), width: 1.4),
          ),
          padding: const EdgeInsets.all(18),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.add_rounded,
                size: 28,
                color: Color(0xFFB45309),
              ),
              Spacer(),
              Text(
                'Adicionar Item',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFB45309),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarketSortChip extends StatelessWidget {
  const _MarketSortChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFDE8CC) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFFB45309) : const Color(0xFFA8A29E),
          ),
        ),
      ),
    );
  }
}

class _MarketGroupedEntries {
  const _MarketGroupedEntries({
    required this.category,
    required this.entries,
  });

  final CategoryOption category;
  final List<MapEntry<int, ShoppingItem>> entries;
}

class _MarketCategoryGroupHeader extends StatelessWidget {
  const _MarketCategoryGroupHeader({
    required this.category,
    required this.count,
    required this.expanded,
    required this.onTap,
  });

  final CategoryOption category;
  final int count;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: category.backgroundColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: category.borderColor),
          ),
          child: Row(
            children: [
              Text(category.emoji),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${category.label} ($count)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: category.foregroundColor,
                  ),
                ),
              ),
              Icon(
                expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: category.foregroundColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
