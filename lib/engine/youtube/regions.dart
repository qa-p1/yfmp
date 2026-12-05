/// Countries YouTube Music publishes charts for (port of ANM regions.py).
const chartRegions = <String, String>{
  'AE': 'United Arab Emirates',
  'AR': 'Argentina',
  'AT': 'Austria',
  'AU': 'Australia',
  'BE': 'Belgium',
  'BO': 'Bolivia',
  'BR': 'Brazil',
  'CA': 'Canada',
  'CH': 'Switzerland',
  'CL': 'Chile',
  'CO': 'Colombia',
  'CR': 'Costa Rica',
  'CZ': 'Czechia',
  'DE': 'Germany',
  'DK': 'Denmark',
  'DO': 'Dominican Republic',
  'EC': 'Ecuador',
  'EE': 'Estonia',
  'EG': 'Egypt',
  'ES': 'Spain',
  'FI': 'Finland',
  'FR': 'France',
  'GB': 'United Kingdom',
  'GT': 'Guatemala',
  'HN': 'Honduras',
  'HU': 'Hungary',
  'ID': 'Indonesia',
  'IE': 'Ireland',
  'IL': 'Israel',
  'IN': 'India',
  'IS': 'Iceland',
  'IT': 'Italy',
  'JP': 'Japan',
  'KE': 'Kenya',
  'KR': 'South Korea',
  'LU': 'Luxembourg',
  'MX': 'Mexico',
  'NG': 'Nigeria',
  'NI': 'Nicaragua',
  'NL': 'Netherlands',
  'NO': 'Norway',
  'NZ': 'New Zealand',
  'PA': 'Panama',
  'PE': 'Peru',
  'PL': 'Poland',
  'PT': 'Portugal',
  'PY': 'Paraguay',
  'RO': 'Romania',
  'RS': 'Serbia',
  'RU': 'Russia',
  'SA': 'Saudi Arabia',
  'SE': 'Sweden',
  'SV': 'El Salvador',
  'TR': 'Türkiye',
  'TZ': 'Tanzania',
  'UA': 'Ukraine',
  'UG': 'Uganda',
  'US': 'United States',
  'UY': 'Uruguay',
  'ZA': 'South Africa',
  'ZW': 'Zimbabwe',
};

const defaultRegion = 'US';

/// A supported chart country for [code], falling back to the default.
String chartRegion(String? code) {
  final n = (code ?? '').trim().toUpperCase();
  return chartRegions.containsKey(n) ? n : defaultRegion;
}

/// Region from a locale string such as `en_IN` or `hi-IN`.
String regionFromLocale(String locale) {
  final parts = locale.split(RegExp('[-_.]'));
  return chartRegion(parts.length > 1 ? parts[1] : null);
}
