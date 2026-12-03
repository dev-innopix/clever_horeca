/// Supported country dial codes for Firebase Phone Authentication.
class CountryCode {
  final String name;
  final String isoCode;
  final String dialCode;
  final String flag;
  final int minLength;
  final int maxLength;

  const CountryCode({
    required this.name,
    required this.isoCode,
    required this.dialCode,
    required this.flag,
    this.minLength = 7,
    this.maxLength = 15,
  });

  String get displayLabel => '$flag $dialCode';
}

abstract final class CountryCodes {
  static const CountryCode defaultCountry = CountryCode(
    name: 'India',
    isoCode: 'IN',
    dialCode: '+91',
    flag: '🇮🇳',
    minLength: 10,
    maxLength: 10,
  );

  static const List<CountryCode> all = [
    defaultCountry,
    CountryCode(
      name: 'United States',
      isoCode: 'US',
      dialCode: '+1',
      flag: '🇺🇸',
      minLength: 10,
      maxLength: 10,
    ),
    CountryCode(
      name: 'United Kingdom',
      isoCode: 'GB',
      dialCode: '+44',
      flag: '🇬🇧',
      minLength: 10,
      maxLength: 11,
    ),
    CountryCode(
      name: 'Netherlands',
      isoCode: 'NL',
      dialCode: '+31',
      flag: '🇳🇱',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      name: 'Germany',
      isoCode: 'DE',
      dialCode: '+49',
      flag: '🇩🇪',
      minLength: 10,
      maxLength: 12,
    ),
    CountryCode(
      name: 'France',
      isoCode: 'FR',
      dialCode: '+33',
      flag: '🇫🇷',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      name: 'Spain',
      isoCode: 'ES',
      dialCode: '+34',
      flag: '🇪🇸',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      name: 'Italy',
      isoCode: 'IT',
      dialCode: '+39',
      flag: '🇮🇹',
      minLength: 9,
      maxLength: 11,
    ),
    CountryCode(
      name: 'United Arab Emirates',
      isoCode: 'AE',
      dialCode: '+971',
      flag: '🇦🇪',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      name: 'Singapore',
      isoCode: 'SG',
      dialCode: '+65',
      flag: '🇸🇬',
      minLength: 8,
      maxLength: 8,
    ),
    CountryCode(
      name: 'Australia',
      isoCode: 'AU',
      dialCode: '+61',
      flag: '🇦🇺',
      minLength: 9,
      maxLength: 9,
    ),
    CountryCode(
      name: 'Canada',
      isoCode: 'CA',
      dialCode: '+1',
      flag: '🇨🇦',
      minLength: 10,
      maxLength: 10,
    ),
  ];
}
