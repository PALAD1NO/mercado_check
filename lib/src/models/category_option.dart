import 'package:flutter/material.dart';

class CategoryOption {
  const CategoryOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.borderColor,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
}

const List<CategoryOption> categoryOptions = [
  CategoryOption(
    id: 'hortifruti',
    label: 'Hortifruti',
    icon: Icons.eco_rounded,
    backgroundColor: Color(0xFFDCFCE7),
    foregroundColor: Color(0xFF15803D),
    borderColor: Color(0xFFBBF7D0),
  ),
  CategoryOption(
    id: 'carnes',
    label: 'Carnes e Peixes',
    icon: Icons.set_meal_rounded,
    backgroundColor: Color(0xFFFEE2E2),
    foregroundColor: Color(0xFFB91C1C),
    borderColor: Color(0xFFFECACA),
  ),
  CategoryOption(
    id: 'laticinios',
    label: 'Laticinios e Ovos',
    icon: Icons.egg_alt_rounded,
    backgroundColor: Color(0xFFDBEAFE),
    foregroundColor: Color(0xFF1D4ED8),
    borderColor: Color(0xFFBFDBFE),
  ),
  CategoryOption(
    id: 'padaria',
    label: 'Padaria e Cereais',
    icon: Icons.bakery_dining_rounded,
    backgroundColor: Color(0xFFFEF3C7),
    foregroundColor: Color(0xFFB45309),
    borderColor: Color(0xFFFDE68A),
  ),
  CategoryOption(
    id: 'mercearia',
    label: 'Mercearia',
    icon: Icons.inventory_2_rounded,
    backgroundColor: Color(0xFFFED7AA),
    foregroundColor: Color(0xFFC2410C),
    borderColor: Color(0xFFFDBA74),
  ),
  CategoryOption(
    id: 'bebidas',
    label: 'Bebidas',
    icon: Icons.local_drink_rounded,
    backgroundColor: Color(0xFFCFFAFE),
    foregroundColor: Color(0xFF0F766E),
    borderColor: Color(0xFFA5F3FC),
  ),
  CategoryOption(
    id: 'higiene',
    label: 'Higiene Pessoal',
    icon: Icons.health_and_safety_rounded,
    backgroundColor: Color(0xFFFCE7F3),
    foregroundColor: Color(0xFFBE185D),
    borderColor: Color(0xFFFBCFE8),
  ),
  CategoryOption(
    id: 'limpeza',
    label: 'Limpeza',
    icon: Icons.cleaning_services_rounded,
    backgroundColor: Color(0xFFF3E8FF),
    foregroundColor: Color(0xFF7E22CE),
    borderColor: Color(0xFFE9D5FF),
  ),
  CategoryOption(
    id: 'pets',
    label: 'Pets',
    icon: Icons.pets_rounded,
    backgroundColor: Color(0xFFECFCCB),
    foregroundColor: Color(0xFF4D7C0F),
    borderColor: Color(0xFFD9F99D),
  ),
  CategoryOption(
    id: 'congelados',
    label: 'Congelados',
    icon: Icons.ac_unit_rounded,
    backgroundColor: Color(0xFFE0F2FE),
    foregroundColor: Color(0xFF0369A1),
    borderColor: Color(0xFFBAE6FD),
  ),
  CategoryOption(
    id: 'outros',
    label: 'Outros',
    icon: Icons.shopping_basket_rounded,
    backgroundColor: Color(0xFFF5F5F4),
    foregroundColor: Color(0xFF57534E),
    borderColor: Color(0xFFE7E5E4),
  ),
];

CategoryOption categoryById(String? id) {
  return categoryOptions.firstWhere(
    (category) => category.id == id,
    orElse: () => categoryOptions.last,
  );
}
