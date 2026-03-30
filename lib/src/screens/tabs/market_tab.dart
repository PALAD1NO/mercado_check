import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_option.dart';
import '../../models/shopping_item.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/item_editor.dart';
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
        (a, b) =>
            a.value.name.toLowerCase().compareTo(b.value.name.toLowerCase()),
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
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFF226E2C),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22226E2C),
                        blurRadius: 18,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shopping_cart_checkout_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Modo carrinho ativo',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E2620),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${appState.items.length} item(ns) em acompanhamento nesta compra.',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: Color(0xFF667066),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.25,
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
                  aspectRatio: 1.25,
                  child: _AddItemCard(onTap: () => _handleAdd(context)),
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
                              onEdit: () =>
                                  _editItem(context, entry.key, entry.value),
                              onDelete: () => context
                                  .read<AppState>()
                                  .removeItem(entry.key),
                            ),
                      ]
                    else
                      for (final entry in indexedItems)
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
                          onEdit: () =>
                              _editItem(context, entry.key, entry.value),
                          onDelete: () =>
                              context.read<AppState>().removeItem(entry.key),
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
    final created = await showItemEditor(context, showPrice: true);
    if (created != null && context.mounted) {
      await context.read<AppState>().addItem(created);
    }
  }

  Future<void> _editItem(
    BuildContext context,
    int index,
    ShoppingItem item,
  ) async {
    final edited = await showItemEditor(context, item: item, showPrice: true);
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
              color: Color(0xFFFDFDFB),
              borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x160F170F),
                  blurRadius: 28,
                  offset: Offset(0, -8),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 46,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCE4D5),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF0E2),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_rounded,
                    color: Color(0xFF1F7A31),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Finalizar Compra',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E2620),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Informe o nome do mercado para salvar esta compra no historico.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: Color(0xFF667066),
                  ),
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
                          backgroundColor: const Color(0xFF1F7A31),
                        ),
                        onPressed: () {
                          if (marketController.text.trim().isNotEmpty) {
                            Navigator.of(
                              context,
                            ).pop(marketController.text.trim());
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

  Future<void> _showLimitDialog(
    BuildContext context,
    double currentLimit,
  ) async {
    final initialValue = currentLimit > 0
        ? currentLimit.toStringAsFixed(2)
        : '';
    _limitController.value = TextEditingValue(
      text: initialValue,
      selection: TextSelection.collapsed(offset: initialValue.length),
    );

    final newLimit = await showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFFFDFDFB),
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 10),
          contentPadding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Definir limite',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E2620),
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Escolha um teto para acompanhar os gastos da compra atual.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.35,
                  color: Color(0xFF667066),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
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
              Navigator.of(
                dialogContext,
              ).pop(double.tryParse(value.replaceAll(',', '.')) ?? 0);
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
                  double.tryParse(_limitController.text.replaceAll(',', '.')) ??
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

    final result =
        groups.entries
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
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: borderColor, width: 1.4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.account_balance_wallet_rounded,
                size: 20,
                color: statusColor,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formatCurrency(currencySymbol, total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E2620),
                      ),
                    ),
                    Text(
                      limit > 0
                          ? 'Limite: ${formatCurrency(currencySymbol, limit)}'
                          : 'Toque para definir o limite',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF586258),
                      ),
                    ),
                    Text(
                      limit <= 0
                          ? 'Sem limite definido'
                          : overBudget
                          ? 'Excedeu ${formatCurrency(currencySymbol, total - limit)}'
                          : 'Restam ${formatCurrency(currencySymbol, remaining)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.05,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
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
            color: const Color(0xFFEAF0E2),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFCEE2CC), width: 1.4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, size: 20, color: Color(0xFF1F7A31)),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Adicionar Item',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1F7A31),
                  ),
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE7EEE0) : const Color(0xFFF4F6EF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? const Color(0xFF1F7A31) : const Color(0xFF7E887E),
          ),
        ),
      ),
    );
  }
}

class _MarketGroupedEntries {
  const _MarketGroupedEntries({required this.category, required this.entries});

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
            color: category.backgroundColor.withAlpha(160),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: category.borderColor),
          ),
          child: Row(
            children: [
              Icon(category.icon, size: 18, color: category.foregroundColor),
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
