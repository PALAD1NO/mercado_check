import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category_option.dart';
import '../models/country_option.dart';
import '../state/app_state.dart';

Future<String?> showCategoryPicker(
  BuildContext context, {
  required String selectedId,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) {
      return FractionallySizedBox(
        heightFactor: 0.88,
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
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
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
                    Icons.category_rounded,
                    color: Color(0xFF1F7A31),
                    size: 28,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Escolha a categoria',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E2620),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Selecione uma opcao para organizar o item.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF667066),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: SingleChildScrollView(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final crossAxisCount = constraints.maxWidth >= 560
                            ? 3
                            : 2;
                        final spacing = 10.0;
                        final itemWidth =
                            (constraints.maxWidth -
                                (spacing * (crossAxisCount - 1))) /
                            crossAxisCount;

                        return Wrap(
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final category in categoryOptions)
                              SizedBox(
                                width: itemWidth,
                                child: _CategoryPickerTile(
                                  category: category,
                                  selected: selectedId == category.id,
                                  onTap: () =>
                                      Navigator.of(context).pop(category.id),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _CategoryPickerTile extends StatelessWidget {
  const _CategoryPickerTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final CategoryOption category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? category.backgroundColor.withAlpha(245)
                : const Color(0xFFFDFDFB),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected ? category.foregroundColor : category.borderColor,
              width: selected ? 1.6 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: category.foregroundColor.withAlpha(28),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : const [],
          ),
          child: Row(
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    color: category.foregroundColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 160),
                opacity: selected ? 1 : 0,
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: category.foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CountrySelector extends StatelessWidget {
  const CountrySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return PopupMenuButton<String>(
      tooltip: 'Selecionar moeda',
      onSelected: (value) => context.read<AppState>().setCountry(value),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      itemBuilder: (context) {
        return [
          for (final country in countryOptions)
            PopupMenuItem<String>(
              value: country.code,
              child: Row(
                children: [
                  Text(country.flag),
                  const SizedBox(width: 10),
                  Expanded(child: Text(country.label)),
                  Text(
                    country.symbol,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
        ];
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE7E5E4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.public, size: 16, color: Color(0xFFA8A29E)),
            const SizedBox(width: 8),
            Text(appState.country.flag),
            const SizedBox(width: 6),
            Text(
              appState.currencySymbol,
              style: const TextStyle(
                color: Color(0xFFB45309),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
