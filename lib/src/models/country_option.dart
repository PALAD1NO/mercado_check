class CountryOption {
  const CountryOption({
    required this.code,
    required this.label,
    required this.flag,
    required this.symbol,
  });

  final String code;
  final String label;
  final String flag;
  final String symbol;
}

const List<CountryOption> countryOptions = [
  CountryOption(code: 'PT', label: 'Portugal', flag: '🇵🇹', symbol: '€'),
  CountryOption(code: 'BR', label: 'Brasil', flag: '🇧🇷', symbol: 'R\$'),
  CountryOption(code: 'US', label: 'Estados Unidos', flag: '🇺🇸', symbol: '\$'),
  CountryOption(code: 'GB', label: 'Reino Unido', flag: '🇬🇧', symbol: '£'),
  CountryOption(code: 'EU', label: 'Europa (€)', flag: '🇪🇺', symbol: '€'),
  CountryOption(code: 'AR', label: 'Argentina', flag: '🇦🇷', symbol: '\$'),
  CountryOption(code: 'MX', label: 'Mexico', flag: '🇲🇽', symbol: '\$'),
  CountryOption(code: 'JP', label: 'Japao', flag: '🇯🇵', symbol: '¥'),
  CountryOption(code: 'CN', label: 'China', flag: '🇨🇳', symbol: '¥'),
  CountryOption(code: 'CA', label: 'Canada', flag: '🇨🇦', symbol: 'CA\$'),
  CountryOption(code: 'AU', label: 'Australia', flag: '🇦🇺', symbol: 'A\$'),
  CountryOption(code: 'CH', label: 'Suica', flag: '🇨🇭', symbol: 'CHF'),
];

CountryOption countryByCode(String? code) {
  return countryOptions.firstWhere(
    (country) => country.code == code,
    orElse: () => countryOptions.first,
  );
}
