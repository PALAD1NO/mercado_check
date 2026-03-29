import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_option.dart';
import '../../models/shopping_item.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/item_editor.dart';
import '../../widgets/selectors.dart';
import '../../widgets/shopping_widgets.dart';

enum SortMode { added, alpha }

class CreateListTab extends StatefulWidget {
  const CreateListTab({super.key});

  @override
  State<CreateListTab> createState() => _CreateListTabState();
}

class _CreateListTabState extends State<CreateListTab> {
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  var _selectedCategory = 'outros';
  var _sortMode = SortMode.added;
  var _groupByCategory = false;
  final Map<String, bool> _expandedCategories = {};

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final selectedCategory = categoryById(_selectedCategory);

    final indexedItems = appState.items.asMap().entries.toList();
    if (_sortMode == SortMode.alpha) {
      indexedItems.sort(
        (a, b) => a.value.name.toLowerCase().compareTo(b.value.name.toLowerCase()),
      );
    }
    final groupedItems = _buildGroupedItems(indexedItems);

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
                    color: const Color(0xFF1F7A31),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x221F7A31),
                        blurRadius: 18,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.checklist_rounded,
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
                        'Planeje com clareza',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E2620),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${appState.items.length} item(ns) pronto(s) para sua proxima ida.',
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
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.add_box_outlined,
                      color: Color(0xFF1F7A31),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Adicionar Item',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        decoration:
                            const InputDecoration(hintText: 'Nome do item'),
                        onSubmitted: (_) => _handleAdd(context),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 78,
                      child: TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: 'Qtd'),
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
                      backgroundColor: const Color(0xFF1F7A31),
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
          const SizedBox(height: 18),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ListContainer(
                  title: 'Itens',
                  count: appState.items.length,
                  actions: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    alignment: WrapAlignment.end,
                    children: [
                      _ActionChip(
                        label: 'Qtd = 1',
                        color: const Color(0xFF047857),
                        onTap: appState.items.isEmpty
                            ? null
                            : () => context
                                .read<AppState>()
                                .setAllItemQuantitiesToOne(),
                      ),
                      _ActionChip(
                        label: '',
                        color: const Color(0xFFDC2626),
                        icon: Icons.delete_outline_rounded,
                        onTap: appState.items.isEmpty
                            ? null
                            : () => context.read<AppState>().clearItems(),
                      ),
                      _SortChip(
                        label: 'A-Z',
                        selected: _sortMode == SortMode.alpha,
                        onTap: () => setState(() {
                          _sortMode = _sortMode == SortMode.alpha
                              ? SortMode.added
                              : SortMode.alpha;
                        }),
                      ),
                      _SortChip(
                        label: 'Agrupar',
                        selected: _groupByCategory,
                        onTap: () => setState(() {
                          _groupByCategory = !_groupByCategory;
                        }),
                      ),
                    ],
                  ),
                  emptyState: const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Nenhum item na lista',
                  ),
                  children: [
                    if (_groupByCategory)
                      for (final group in groupedItems) ...[
                        _CategoryGroupHeader(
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
                              trailingTotal: false,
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
                          trailingTotal: false,
                          onEdit: () => _editItem(context, entry.key, entry.value),
                          onDelete: () => context.read<AppState>().removeItem(
                                entry.key,
                              ),
                        ),
                  ],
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
            price: 0,
            category: _selectedCategory,
          ),
        );

    _nameController.clear();
    _quantityController.text = '1';
  }

  bool _isCategoryExpanded(String categoryId) {
    return _expandedCategories[categoryId] ?? true;
  }

  List<_GroupedEntries> _buildGroupedItems(
    List<MapEntry<int, ShoppingItem>> indexedItems,
  ) {
    final groups = <String, List<MapEntry<int, ShoppingItem>>>{};
    for (final entry in indexedItems) {
      groups.putIfAbsent(entry.value.category, () => []).add(entry);
    }

    final result = groups.entries
        .map(
          (entry) => _GroupedEntries(
            category: categoryById(entry.key),
            entries: entry.value,
          ),
        )
        .toList()
      ..sort((a, b) => a.category.label.compareTo(b.category.label));

    return result;
  }

  Future<void> _editItem(
    BuildContext context,
    int index,
    ShoppingItem item,
  ) async {
    final edited = await showItemEditor(
      context,
      item: item,
      showPrice: false,
    );
    if (edited != null && context.mounted) {
      await context.read<AppState>().updateItem(index, edited);
    }
  }
}

class _SortChip extends StatelessWidget {
  const _SortChip({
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

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.color,
    required this.onTap,
    this.icon,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withAlpha(18),
          borderRadius: BorderRadius.circular(14),
        ),
        child: icon != null
            ? Icon(
                icon,
                size: 18,
                color: onTap == null ? const Color(0xFFA8A29E) : color,
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: onTap == null ? const Color(0xFFA8A29E) : color,
                ),
              ),
      ),
    );
  }
}

class _GroupedEntries {
  const _GroupedEntries({
    required this.category,
    required this.entries,
  });

  final CategoryOption category;
  final List<MapEntry<int, ShoppingItem>> entries;
}

class _CategoryGroupHeader extends StatelessWidget {
  const _CategoryGroupHeader({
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
              Icon(
                category.icon,
                size: 18,
                color: category.foregroundColor,
              ),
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
