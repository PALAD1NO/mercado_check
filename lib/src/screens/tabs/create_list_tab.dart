import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/category_option.dart';
import '../../models/shopping_item.dart';
import '../../state/app_state.dart';
import '../../widgets/common.dart';
import '../../widgets/item_editor.dart';
import '../../widgets/selectors.dart';
import '../../widgets/shopping_widgets.dart';

enum SortMode { added, alpha, category }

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
    } else if (_sortMode == SortMode.category) {
      indexedItems.sort((a, b) => a.value.category.compareTo(b.value.category));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const SectionHeader(
            title: 'Criar Lista',
            subtitle: 'Adicione itens a sua lista de compras',
          ),
          const SizedBox(height: 18),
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
                        label: 'Apagar tudo',
                        color: const Color(0xFFDC2626),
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
                        label: 'Categoria',
                        selected: _sortMode == SortMode.category,
                        onTap: () => setState(() {
                          _sortMode = _sortMode == SortMode.category
                              ? SortMode.added
                              : SortMode.category;
                        }),
                      ),
                    ],
                  ),
                  emptyState: const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'Nenhum item na lista',
                  ),
                  children: [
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

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withAlpha(24),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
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
