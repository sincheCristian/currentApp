import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/currency_service.dart';

class ConvertScreen extends StatefulWidget {
  const ConvertScreen({super.key});

  @override
  State<ConvertScreen> createState() => _ConvertScreenState();
}

class _ConvertScreenState extends State<ConvertScreen> {
  static const _prefsKeyBaseCurrency = 'base_currency';
  static const _prefsKeySelectedTargets = 'selected_targets';

  String baseCurrency = 'EUR';
  double enteredAmount = 1.0;
  Map<String, double> conversionResults = {};

  List<String> selectedTargets = ['USD', 'GBP', 'JPY', 'XOF', 'XAF'];

  List<String> get targetCurrencies => selectedTargets;

  Map<String, String> symbols = {};
  List<String> codes = [];
  bool loadingSymbols = true;
  bool loadingRate = true;

  // Top ~100 most used currency codes (ordered)
  static const List<String> topCurrencies = [
    'USD','EUR','JPY','GBP','AUD','CAD','CHF','CNY','HKD','NZD',
    'SEK','KRW','SGD','NOK','MXN','INR','RUB','ZAR','TRY','BRL',
    'TWD','DKK','PLN','THB','IDR','HUF','CZK','ILS','CLP','PHP',
    'AED','COP','SAR','MAD','PEN','VND','KES','RON','ARS','UAH',
    'MYR','BGN','HRK','LKR','BHD','KWD','OMR','QAR','JOD','ISK',
    'DZD','EGP','NGN','TND','BDT','PKR','GEL','KZT','UYU','LBP',
    'NPR','BYN','RSD','BAM','MKD','BOB','PAB','CRC','MUR','MZN',
    'MVR','BZD','GHS','BND','XOF','XAF','XCD','XPF','KHR','LAK',
    'TTD','SCR','TZS','MNT','ZMW','UZS','MOP','SLL','LRD','SYP',
  ];

  static const Map<String, String> currencyNamesFallback = {
    'XOF': 'CFA Franc BCEAO',
    'XAF': 'CFA Franc BEAC',
    'KRW': 'South Korean Won',
    'PHP': 'Philippine Peso',
  };

  // Mapping some currency codes to emoji flags or symbols (fallback to code letters)
  static const Map<String, String> currencyEmoji = {
    'USD': '🇺🇸','EUR':'🇪🇺','JPY':'🇯🇵','GBP':'🇬🇧','AUD':'🇦🇺','CAD':'🇨🇦','CHF':'🇨🇭','CNY':'🇨🇳','HKD':'🇭🇰','NZD':'🇳🇿',
    'SEK':'🇸🇪','KRW':'🇰🇷','SGD':'🇸🇬','NOK':'🇳🇴','MXN':'🇲🇽','INR':'🇮🇳','RUB':'🇷🇺','ZAR':'🇿🇦','TRY':'🇹🇷','BRL':'🇧🇷',
    'TWD':'🇹🇼','DKK':'🇩🇰','PLN':'🇵🇱','THB':'🇹🇭','IDR':'🇮🇩','HUF':'🇭🇺','CZK':'🇨🇿','ILS':'🇮🇱','CLP':'🇨🇱','PHP':'🇵🇭',
    'AED':'🇦🇪','COP':'🇨🇴','SAR':'🇸🇦','PEN':'🇵🇪','VND':'🇻🇳','KES':'🇰🇪','RON':'🇷🇴','ARS':'🇦🇷','UAH':'🇺🇦','MYR':'🇲🇾',
    'BGN':'🇧🇬','HRK':'🇭🇷','LKR':'🇱🇰','BHD':'🇧🇭','KWD':'🇰🇼','OMR':'🇴🇲','QAR':'🇶🇦','JOD':'🇯🇴','ISK':'🇮🇸','DZD':'🇩🇿',
    'EGP':'🇪🇬','NGN':'🇳🇬','TND':'🇹🇳','BDT':'🇧🇩','PKR':'🇵🇰','GEL':'🇬🇪','KZT':'🇰🇿','UYU':'🇺🇾','LBP':'🇱🇧','NPR':'🇳🇵',
    'BYN':'🇧🇾','RSD':'🇷🇸','BAM':'🇧🇦','MKD':'🇲🇰','BOB':'🇧🇴','PAB':'🇵🇦','CRC':'🇨🇷','MUR':'🇲🇺','MZN':'🇲🇿','MVR':'🇲🇻',
    'BZD':'🇧🇿','GHS':'🇬🇭','BND':'🇧🇳','XCD':'🇨🇲','XPF':'₣','KHR':'🇰🇭','LAK':'🇱🇦','BWP':'🇧🇼','RWF':'🇷🇼','TMT':'🇹🇲',
    'KGS':'🇰🇬','MDL':'🇲🇩','VUV':'🇻🇺','SVC':'🇸🇻','HTG':'🇭🇹','GYD':'🇬🇾','SRD':'🇸🇷','TTD':'🇹🇹','SCR':'🇸🇨','TZS':'🇹🇿',
    'MNT':'🇲🇳','ZMW':'🇿🇲','UZS':'🇺🇿','MOP':'🇲🇴','SLL':'🇸🇱','LRD':'🇱🇷','SYP':'🇸🇾','XOF':'CFA','XAF':'CFA',
  };

  final TextEditingController _amountController = TextEditingController(text: '1.00');

  @override
  void initState() {
    super.initState();
    _loadSymbols();
    _loadSavedPreferences();
  }

  Future<void> _testApi() async {
    showDialog(
        context: context,
        builder: (ctx) => const AlertDialog(content: SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))));
    String message = '';
    try {
      final syms = await CurrencyService.fetchSymbols();
      final sample = topCurrencies.take(6).toList();
      final rates = await CurrencyService.latestForSymbols(baseCurrency, sample);
      message = 'Symbols: ${syms.length} loaded\nRates sample:\n';
      for (final k in sample) {
        message += '$k: ${rates[k]?.toStringAsFixed(6) ?? 'n/a'}\n';
      }
    } catch (e) {
      message = 'Error: ${e.toString()}';
    }
    Navigator.of(context).pop();
    showDialog(context: context, builder: (ctx) => AlertDialog(title: const Text('API Test'), content: SingleChildScrollView(child: Text(message)), actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))]));
  }

  Future<void> _loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBase = prefs.getString(_prefsKeyBaseCurrency);
    final savedTargets = prefs.getStringList(_prefsKeySelectedTargets);

    setState(() {
      if (savedBase != null && savedBase.isNotEmpty) {
        baseCurrency = savedBase;
      }
      if (savedTargets != null && savedTargets.isNotEmpty) {
        selectedTargets = savedTargets.where((c) => c != baseCurrency).toSet().toList();
      }
      if (selectedTargets.length > 5) {
        selectedTargets = selectedTargets.take(5).toList();
      }
      while (selectedTargets.length < 5) {
        for (final code in topCurrencies) {
          if (code != baseCurrency && !selectedTargets.contains(code)) {
            selectedTargets.add(code);
          }
          if (selectedTargets.length == 5) break;
        }
      }
    });

    await _updateConversion();
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKeyBaseCurrency, baseCurrency);
    await prefs.setStringList(_prefsKeySelectedTargets, selectedTargets);
  }

  Future<void> _loadSymbols() async {
    setState(() {
      loadingSymbols = true;
    });
    try {
      symbols = await CurrencyService.fetchSymbols();
      for (final code in topCurrencies) {
        symbols.putIfAbsent(code, () => currencyNamesFallback[code] ?? code);
      }
      for (final entry in currencyNamesFallback.entries) {
        symbols.putIfAbsent(entry.key, () => entry.value);
      }
      codes = symbols.keys.toList()..sort();
    } catch (e) {
      // ignore errors for now
    }
    setState(() {
      loadingSymbols = false;
    });
  }

  Future<void> _updateConversion() async {
    setState(() => loadingRate = true);
    final amt = double.tryParse(_amountController.text.replaceAll(',', '.')) ?? 0.0;
    enteredAmount = amt;
    final targets = targetCurrencies;
    final results = <String, double>{};
    String? errorMessage;

    try {
      final rates = await CurrencyService.latestForSymbols(baseCurrency, targets);
      for (final code in targets) {
        final rate = rates[code];
        if (rate != null) {
          results[code] = rate * enteredAmount;
        }
      }
      for (final code in targets) {
        if (!results.containsKey(code)) {
          try {
            final rate = await CurrencyService.getRate(baseCurrency, code);
            results[code] = rate * enteredAmount;
          } catch (_) {
            // ignore missing result
          }
        }
      }
      if (results.isEmpty) throw Exception('No conversion results available');
    } catch (e) {
      errorMessage = e.toString();
      debugPrint('conversion failed: $errorMessage');
    }

    setState(() {
      conversionResults = results;
      loadingRate = false;
    });

    if (results.isEmpty) {
      final details = errorMessage != null ? '\n${errorMessage}' : '';
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(
          children: [
            const Icon(Icons.wifi_off, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Conversion impossible. Vérifiez votre connexion.$details',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        action: SnackBarAction(label: 'Réessayer', onPressed: () => _updateConversion(), textColor: Colors.yellowAccent),
        duration: const Duration(seconds: 6),
        backgroundColor: const Color(0xFF0D1B25),
      ));
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: const [
                CircleAvatar(backgroundColor: Colors.white12, child: Icon(Icons.swap_calls)),
                SizedBox(width: 8),
                Text('FX Pro', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 18),
            _rateCard(),
            const SizedBox(height: 18),
            _conversionCard(),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/history'),
                    icon: const Icon(Icons.history),
                    label: const Text('History'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F2A33)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _rateCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFF0F2A33), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MONTANT SAISI EN $baseCurrency', style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 8),
          Text('${enteredAmount.toStringAsFixed(2)} $baseCurrency', style: const TextStyle(color: Colors.amberAccent, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Conversion automatique vers toutes les autres devises', style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _conversionCard() {
    final targets = targetCurrencies;
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF0F2A33), borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _amountRow(),
              const SizedBox(height: 12),
              if (loadingRate)
                const SizedBox(height: 70, child: Center(child: CircularProgressIndicator()))
              else
                Column(
                  children: targets.asMap().entries.map((entry) {
                    final index = entry.key;
                    final code = entry.value;
                    final value = conversionResults[code];
                    final label = symbols[code] ?? currencyNamesFallback[code];
                    final rate = value != null && enteredAmount != 0 ? value / enteredAmount : null;
                    final emoji = currencyEmoji[code];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Material(
                        color: const Color(0xFF041A21),
                        borderRadius: BorderRadius.circular(12),
                        child: ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          tileColor: const Color(0xFF041A21),
                          onTap: () => _pickTargetCurrency(index),
                          leading: emoji != null ? CircleAvatar(child: Text(emoji)) : CircleAvatar(child: Text(code.substring(0, 2)) ),
                          title: Text(label == null ? code : '$code — $label', style: const TextStyle(color: Colors.white)),
                          subtitle: rate != null ? Text('1 $baseCurrency = ${rate.toStringAsFixed(4)} $code', style: const TextStyle(color: Colors.white70)) : null,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                value != null ? value.toStringAsFixed(2) : 'n/a',
                                style: TextStyle(
                                  color: value != null
                                      ? (value > enteredAmount ? Colors.greenAccent : Colors.orangeAccent)
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.edit, color: Colors.white70, size: 18),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _amountRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Montant', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 6),
              TextField(
                controller: _amountController,
                style: const TextStyle(fontSize: 28, color: Colors.amberAccent, fontWeight: FontWeight.bold),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                onChanged: (v) => _updateConversion(),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: loadingSymbols ? null : _showCurrencyPicker,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFF041A21), borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                Text(baseCurrency, style: const TextStyle(color: Colors.white)),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_drop_down, color: Colors.white70),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<String?> _openCurrencyPicker(List<String> available, String baseForSubtitle) async {
    Map<String, double> rates = {};
    try {
      rates = await CurrencyService.latestForSymbols(baseForSubtitle, available);
    } catch (_) {
      rates = {};
    }

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(builder: (context, setStateSheet) {
          final list = query.isEmpty
              ? available
              : available.where((c) {
                  final name = (symbols[c] ?? '').toLowerCase();
                  return c.toLowerCase().contains(query.toLowerCase()) || name.contains(query.toLowerCase());
                }).toList();

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: TextField(
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search currency'),
                      onChanged: (v) => setStateSheet(() => query = v),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final code = list[i];
                        final label = symbols[code] ?? currencyNamesFallback[code];
                        final rate = rates[code];
                        String? subtitle;
                        if (rate != null && rate != 0) {
                          subtitle = '1 $baseForSubtitle = ${rate.toStringAsFixed(4)} $code';
                        }
                        final emoji = currencyEmoji[code];
                        return ListTile(
                          leading: emoji != null ? CircleAvatar(child: Text(emoji)) : CircleAvatar(child: Text(code.substring(0, 2))),
                          title: Text(label == null ? code : '$code — $label'),
                          subtitle: subtitle == null ? null : Text(subtitle),
                          onTap: () => Navigator.of(ctx).pop(code),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        });
      },
    );

    return selected;
  }

  Future<void> _showCurrencyPicker() async {
    final available = codes.isNotEmpty ? codes.where((c) => c != baseCurrency).toList() : topCurrencies.where((c) => c != baseCurrency).toList();
    final selected = await _openCurrencyPicker(available, baseCurrency);
    if (selected != null) {
      setState(() {
        baseCurrency = selected;
        selectedTargets.remove(selected);
        while (selectedTargets.length < 5) {
          for (final code in topCurrencies) {
            if (code != baseCurrency && !selectedTargets.contains(code)) {
              selectedTargets.add(code);
            }
            if (selectedTargets.length == 5) break;
          }
        }
      });
      await _savePreferences();
      await _updateConversion();
    }
  }

  Future<void> _pickTargetCurrency(int index) async {
    final used = {...selectedTargets}..remove(selectedTargets[index]);
    final available = codes.isNotEmpty
        ? codes.where((c) => c != baseCurrency && !used.contains(c)).toList()
        : topCurrencies.where((c) => c != baseCurrency && !used.contains(c)).toList();

    final selected = await _openCurrencyPicker(available, baseCurrency);
    if (selected != null) {
      setState(() {
        selectedTargets[index] = selected;
      });
      await _savePreferences();
      await _updateConversion();
    }
  }

}
