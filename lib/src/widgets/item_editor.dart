import 'package:flutter/material.dart';

import '../models/category_option.dart';
import '../models/shopping_item.dart';
import 'selectors.dart';

Future<ShoppingItem?> showItemEditor(
  BuildContext context, {
  ShoppingItem? item,
  required bool showPrice,
}) async {
  final nameController = TextEditingController(text: item?.name ?? '');
  final quantityController =
      TextEditingController(text: (item?.quantity ?? 1).toString());
  final priceController = TextEditingController(
    text: showPrice ? (item?.price ?? 0).toStringAsFixed(2) : '0',
  );
  var selectedCategory = item?.category ?? 'outros';

  return showModalBottomSheet<ShoppingItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final selected = categoryById(selectedCategory);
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
                  Text(
                    item == null ? 'Novo Item' : 'Editar Item',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nome'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantidade'),
                  ),
                  if (showPrice) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(labelText: 'Preco'),
                    ),
                  ],
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () async {
                      final result = await showCategoryPicker(
                        context,
                        selectedId: selectedCategory,
                      );
                      if (result != null) {
                        setModalState(() => selectedCategory = result);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: selected.backgroundColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: selected.borderColor),
                      ),
                      child: Row(
                        children: [
                          Text(selected.emoji),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              selected.label,
                              style: TextStyle(
                                color: selected.foregroundColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: selected.foregroundColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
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
                            backgroundColor: const Color(0xFFB45309),
                          ),
                          onPressed: () {
                            final createdItem = ShoppingItem(
                              name: nameController.text.trim(),
                              quantity:
                                  int.tryParse(quantityController.text) ?? 1,
                              price: showPrice
                                  ? double.tryParse(
                                          priceController.text.replaceAll(',', '.'),
                                        ) ??
                                      0
                                  : 0,
                              category: selectedCategory,
                            );
                            if (createdItem.name.isEmpty) return;
                            Navigator.of(context).pop(createdItem);
                          },
                          child: const Text('Salvar'),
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
    },
  );
}
