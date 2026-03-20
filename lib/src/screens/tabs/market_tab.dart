import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_option.dart';
import '../../models/shopping_item.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/item_editor.dart';
import '../../widgets/selectors.dart';
import '../../widgets/shopping_widgets.dart';

enum MarketSortMode { added, alpha, category }

class MarketTab extends StatefulWidget {
  const MarketTab({super.key});

  @override
  State<MarketTab> createState() => _MarketTabState();
}

class _MarketTabState extends State<MarketTab> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _priceController = TextEditingController();
  final _limitController = TextEditingController();
  final _limitFocusNode = FocusNode();
  var _selectedCategory = 'outros';
  var _sortMode = MarketSortMode.added;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _limitController.dispose();
    _limitFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final selectedCategory = categoryById(_selectedCategory);

    final limitText = appState.limit > 0 ? appState.limit.toStringAsFixed(2) : '';
    if (!_limitFocusNode.hasFocus && _limitController.text != limitText) {
      _limitController.value = TextEditingValue(
        text: limitText,
        selection: TextSelection.collapsed(offset: limitText.length),
      );
    }

    final indexedItems = appState.items.asMap().entries.toList();
    if (_sortMode == MarketSortMode.alpha) {
      indexedItems.sort(
        (a, b) => a.value.name.toLowerCase().compareTo(b.value.name.toLowerCase()),
      );
    } else if (_sortMode == MarketSortMode.category) {
      indexedItems.sort((a, b) => a.value.category.compareTo(b.value.category));
    }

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
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Limite de Gastos',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _limitController,
                        focusNode: _limitFocusNode,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Valor limite (${appState.currencySymbol})',
                        ),
                        onChanged: (value) {
                          context.read<AppState>().setLimit(
                                double.tryParse(value.replaceAll(',', '.')) ?? 0,
                              );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatCurrency(appState.currencySymbol, appState.total),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1C1917),
                          ),
                        ),
                        if (appState.limit > 0)
                          Text(
                            overBudget
                                ? 'Excedeu ${formatCurrency(appState.currencySymbol, appState.total - appState.limit)}'
                                : 'Restante: ${formatCurrency(appState.currencySymbol, appState.remaining)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: overBudget
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFFA8A29E),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                if (appState.limit > 0) ...[
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      value: percent,
                      backgroundColor: const Color(0xFFF1F5F9),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        overBudget
                            ? const Color(0xFFEF4444)
                            : nearBudget
                                ? const Color(0xFFF59E0B)
                                : const Color(0xFF10B981),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Adicionar Item',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(hintText: 'Nome'),
                        onSubmitted: (_) => _handleAdd(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 66,
                      child: TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: 'Qtd'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 84,
                      child: TextField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration:
                            InputDecoration(hintText: appState.currencySymbol),
                        onSubmitted: (_) => _handleAdd(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CategoryPill(
                  category: selectedCategory,
                  expanded: true,
                  onTap: () async {
                    final result = await showCategoryPicker(
                      context,
                      selectedId: _selectedCategory,
                    );
                    if (result != null) {
                      setState(() => _selectedCategory = result);
                    }
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFB45309),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => _handleAdd(context),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Adicionar a Lista'),
                  ),
                ),
              ],
            ),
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
                        label: 'Categoria',
                        selected: _sortMode == MarketSortMode.category,
                        onTap: () => setState(() {
                          _sortMode = _sortMode == MarketSortMode.category
                              ? MarketSortMode.added
                              : MarketSortMode.category;
                        }),
                      ),
                    ],
                  ),
                  emptyState: const EmptyState(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Lista vazia',
                  ),
                  children: [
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
    if (_nameController.text.trim().isEmpty) return;

    await context.read<AppState>().addItem(
          ShoppingItem(
            name: _nameController.text.trim(),
            quantity: int.tryParse(_quantityController.text) ?? 1,
            price: double.tryParse(_priceController.text.replaceAll(',', '.')) ?? 0,
            category: _selectedCategory,
          ),
        );

    _nameController.clear();
    _quantityController.text = '1';
    _priceController.clear();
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
