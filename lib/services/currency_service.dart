import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyService {
  static const _primary = 'https://open.er-api.com/v6';
  static const _fallback = 'https://api.frankfurter.app';

  /// Fetch available currency symbols. Returns map code -> description.
  static Future<Map<String, String>> fetchSymbols() async {
    final symbols = <String, String>{};

    // Try to fetch a list of currencies from frankfurter (code -> name)
    try {
      final furi = Uri.parse('$_fallback/currencies');
      final fres = await http.get(furi).timeout(const Duration(seconds: 10));
      print('fetchSymbols fallback: ${furi.toString()} -> ${fres.statusCode}');
      print('fetchSymbols fallback body: ${fres.body}');
      if (fres.statusCode == 200) {
        final fmap = json.decode(fres.body) as Map<String, dynamic>;
        fmap.forEach((k, v) {
          symbols[k.toString()] = v.toString();
        });
      }
    } catch (e) {
      print('fetchSymbols fallback failed: $e');
    }

    // If the fallback didn't return names, at least load the currency codes by rates
    if (symbols.isEmpty) {
      try {
        final uri = Uri.parse('$_primary/latest/USD');
        final res = await http.get(uri).timeout(const Duration(seconds: 10));
        print('fetchSymbols primary: ${uri.toString()} -> ${res.statusCode}');
        print('fetchSymbols primary body: ${res.body}');
        if (res.statusCode == 200) {
          final data = json.decode(res.body) as Map<String, dynamic>;
          final rates = data['rates'] as Map<String, dynamic>?;
          if (rates != null) {
            rates.keys.forEach((code) => symbols[code] = code);
            symbols['USD'] = 'United States Dollar';
          }
        }
      } catch (e) {
        print('fetchSymbols primary failed: $e');
      }
    }

    return symbols;
  }

  static Future<double> convert(String from, String to, double amount) async {
    final r = await getRate(from, to);
    return r * amount;
  }

  static Future<double?> _tryPrimaryRate(String from, String to) async {
    try {
      final uri = Uri.parse('$_primary/latest/$from');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      print('getRate primary: ${uri.toString()} -> ${res.statusCode}');
      print('getRate primary body: ${res.body}');
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        if (data['result'] == 'success') {
          final rates = data['rates'] as Map<String, dynamic>?;
          if (rates != null && rates[to] != null) {
            return (rates[to] as num).toDouble();
          }
        }
      }
    } catch (e) {
      print('getRate primary failed: $e');
    }
    return null;
  }

  static Future<double?> _tryFallbackRate(String from, String to) async {
    try {
      final furi = Uri.parse('$_fallback/latest?from=$from&to=$to');
      final fres = await http.get(furi).timeout(const Duration(seconds: 10));
      print('getRate fallback: ${furi.toString()} -> ${fres.statusCode}');
      print('getRate fallback body: ${fres.body}');
      if (fres.statusCode == 200) {
        final fdata = json.decode(fres.body) as Map<String, dynamic>;
        final frates = fdata['rates'] as Map<String, dynamic>?;
        if (frates != null && frates[to] != null) {
          return (frates[to] as num).toDouble();
        }
      }
    } catch (e) {
      print('getRate fallback failed: $e');
    }
    return null;
  }

  static Future<Map<String, double>?> _primaryRates(String base) async {
    try {
      final uri = Uri.parse('$_primary/latest/$base');
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      print('rates primary: ${uri.toString()} -> ${res.statusCode}');
      print('rates primary body: ${res.body}');
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        if (data['result'] == 'success') {
          final allRates = data['rates'] as Map<String, dynamic>?;
          if (allRates != null) {
            return Map<String, double>.fromEntries(allRates.entries.where((e) => e.value is num).map((e) => MapEntry(e.key.toString(), (e.value as num).toDouble())));
          }
        }
      }
    } catch (e) {
      print('primaryRates failed: $e');
    }
    return null;
  }

  static Future<Map<String, double>?> _fallbackRates(String base, [List<String>? symbols]) async {
    try {
      final url = symbols == null ? '$_fallback/latest?from=$base' : '$_fallback/latest?from=$base&to=${symbols.join(',')}';
      final uri = Uri.parse(url);
      final res = await http.get(uri).timeout(const Duration(seconds: 10));
      print('rates fallback: ${uri.toString()} -> ${res.statusCode}');
      print('rates fallback body: ${res.body}');
      if (res.statusCode == 200) {
        final data = json.decode(res.body) as Map<String, dynamic>;
        final frates = data['rates'] as Map<String, dynamic>?;
        if (frates != null) {
          return Map<String, double>.fromEntries(frates.entries.where((e) => e.value is num).map((e) => MapEntry(e.key.toString(), (e.value as num).toDouble())));
        }
      }
    } catch (e) {
      print('fallbackRates failed: $e');
    }
    return null;
  }

  static Future<double> getRate(String from, String to) async {
    if (from == to) return 1.0;

    final primaryDirect = await _tryPrimaryRate(from, to);
    if (primaryDirect != null) return primaryDirect;

    final fallbackDirect = await _tryFallbackRate(from, to);
    if (fallbackDirect != null) return fallbackDirect;

    for (final commonBase in ['USD', 'EUR']) {
      final primaryCommon = await _primaryRates(commonBase);
      if (primaryCommon != null && primaryCommon.containsKey(from) && primaryCommon.containsKey(to)) {
        return primaryCommon[to]! / primaryCommon[from]!;
      }
      final fallbackCommon = await _fallbackRates(commonBase, [from, to]);
      if (fallbackCommon != null && fallbackCommon.containsKey(from) && fallbackCommon.containsKey(to)) {
        return fallbackCommon[to]! / fallbackCommon[from]!;
      }
    }

    throw Exception('Rate not available');
  }

  static Future<Map<String, double>> latestForSymbols(String base, List<String> symbols) async {
    final symbolSet = symbols.toSet();
    final rates = <String, double>{};

    final primaryAll = await _primaryRates(base);
    if (primaryAll != null) {
      for (final code in symbols) {
        if (primaryAll.containsKey(code)) {
          rates[code] = primaryAll[code]!;
        }
      }
      if (rates.isNotEmpty) return rates;
    }

    final fallbackAll = await _fallbackRates(base, symbols);
    if (fallbackAll != null && fallbackAll.isNotEmpty) {
      return fallbackAll;
    }

    for (final commonBase in ['USD', 'EUR']) {
      final primaryCommon = await _primaryRates(commonBase);
      if (primaryCommon != null && primaryCommon.containsKey(base)) {
        for (final code in symbols) {
          if (primaryCommon.containsKey(code)) {
            rates[code] = primaryCommon[code]! / primaryCommon[base]!;
          }
        }
        if (rates.isNotEmpty) return rates;
      }
      final fallbackCommon = await _fallbackRates(commonBase, [base, ...symbols]);
      if (fallbackCommon != null && fallbackCommon.containsKey(base)) {
        for (final code in symbols) {
          if (fallbackCommon.containsKey(code)) {
            rates[code] = fallbackCommon[code]! / fallbackCommon[base]!;
          }
        }
        if (rates.isNotEmpty) return rates;
      }
    }

    return rates;
  }
}
