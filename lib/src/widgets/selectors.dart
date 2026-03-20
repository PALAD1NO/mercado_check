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
      return Container(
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
              'Escolha a categoria',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final category in categoryOptions)
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => Navigator.of(context).pop(category.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: category.backgroundColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: selectedId == category.id
                              ? category.foregroundColor
                              : category.borderColor,
                          width: selectedId == category.id ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(category.emoji),
                          const SizedBox(width: 8),
                          Text(
                            category.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: category.foregroundColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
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
