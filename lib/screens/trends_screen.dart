import 'package:flutter/material.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  final cardColor = const Color(0xFF0D1720);
  final accentColor = const Color(0xFF3AD29F);
  final highlightColor = const Color(0xFF1B3748);

  final List<String> _currencies = ['EUR', 'USD', 'JPY', 'XAF'];
  String _selectedCurrency = 'EUR';
  final List<String> _periods = ['Jour', 'Mois', 'An'];
  String _selectedPeriod = 'Jour';

  final Map<String, Map<String, dynamic>> _currencyData = {
    'EUR': {
      'price': '1.0842',
      'change': '+0.18%',
      'unit': 'EUR',
      'low': '1.0679',
      'high': '1.0972',
      'text': 'Évolution de la valeur EUR sur le marché. Suivez le mouvement du dernier mois.',
      'data': {
        'Jour': {
          'points': [1.073, 1.078, 1.082, 1.080, 1.084, 1.086, 1.089],
          'labels': ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
        },
        'Mois': {
          'points': [1.058, 1.064, 1.072, 1.078, 1.082, 1.086, 1.084],
          'labels': ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil'],
        },
        'An': {
          'points': [0.98, 1.01, 1.05, 1.07, 1.08, 1.09, 1.084],
          'labels': ['2019', '2020', '2021', '2022', '2023', '2024', '2025'],
        },
      },
    },
    'USD': {
      'price': '1.0000',
      'change': '-0.05%',
      'unit': 'USD',
      'low': '0.98',
      'high': '1.02',
      'text': 'Cours USD en tendance stable. Surveillez les variations sur l’année.',
      'data': {
        'Jour': {
          'points': [0.995, 0.998, 1.000, 0.997, 0.999, 1.001, 1.000],
          'labels': ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
        },
        'Mois': {
          'points': [0.98, 0.99, 1.00, 1.01, 1.00, 0.99, 1.00],
          'labels': ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil'],
        },
        'An': {
          'points': [0.95, 0.97, 0.99, 1.00, 1.01, 1.00, 1.00],
          'labels': ['2019', '2020', '2021', '2022', '2023', '2024', '2025'],
        },
      },
    },
    'JPY': {
      'price': '149.32',
      'change': '+0.12%',
      'unit': 'JPY',
      'low': '148.25',
      'high': '150.10',
      'text': 'Valeur JPY synchronisée aux dernières annonces. Suivez sa progression sur l’année.',
      'data': {
        'Jour': {
          'points': [148.8, 149.0, 149.1, 149.0, 149.2, 149.3, 149.3],
          'labels': ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
        },
        'Mois': {
          'points': [147.0, 147.8, 148.5, 149.0, 149.4, 149.6, 149.3],
          'labels': ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil'],
        },
        'An': {
          'points': [132, 138, 142, 145, 148, 149, 149.3],
          'labels': ['2019', '2020', '2021', '2022', '2023', '2024', '2025'],
        },
      },
    },
    'XAF': {
      'price': '1.0000',
      'change': '+0.02%',
      'unit': 'XAF',
      'low': '0.9985',
      'high': '1.0018',
      'text': 'Valeur XAF très stable. Parfait pour suivre la tendance sur mois et année.',
      'data': {
        'Jour': {
          'points': [0.999, 1.000, 1.000, 1.001, 1.001, 1.000, 1.000],
          'labels': ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'],
        },
        'Mois': {
          'points': [0.998, 0.999, 1.000, 1.001, 1.001, 1.000, 1.000],
          'labels': ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Juin', 'Juil'],
        },
        'An': {
          'points': [0.96, 0.98, 0.99, 1.00, 1.00, 1.00, 1.00],
          'labels': ['2019', '2020', '2021', '2022', '2023', '2024', '2025'],
        },
      },
    },
  };

  int get _selectedIndex => _currencies.indexOf(_selectedCurrency);

  void _selectCurrency(String currency) {
    setState(() {
      _selectedCurrency = currency;
    });
  }

  void _selectPeriod(String period) {
    setState(() {
      _selectedPeriod = period;
    });
  }

  @override
  Widget build(BuildContext context) {
    final current = _currencyData[_selectedCurrency]!;
    final currentPeriod = current['data'][_selectedPeriod] as Map<String, dynamic>;
    final points = List<double>.from(currentPeriod['points'] as List<dynamic>);
    final labels = List<String>.from(currentPeriod['labels'] as List<dynamic>);

    return Scaffold(
      backgroundColor: const Color(0xFF06121C),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Color(0xFF0F293C),
                        child: Icon(Icons.attach_money, color: Color(0xFF7BD0FF)),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('FX Pro', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          SizedBox(height: 2),
                          Text('PRECISION LEDGER', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: highlightColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(_selectedCurrency, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text('ANALYSE HISTORIQUE', style: TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(24)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Graphique de tendance', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(current['price'] as String, style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(current['unit'] as String, style: const TextStyle(color: Colors.white54, fontSize: 14)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: const Color(0xFF0B3D27), borderRadius: BorderRadius.circular(12)),
                              child: Text(current['change'] as String, style: const TextStyle(color: Color(0xFF3AD29F), fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: _currencies.map((currency) {
                            final selected = currency == _selectedCurrency;
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: ChoiceChip(
                                label: Text(currency, style: TextStyle(color: selected ? Colors.black : Colors.white)),
                                selected: selected,
                                selectedColor: const Color(0xFF7BD0FF),
                                backgroundColor: const Color(0xFF122131),
                                onSelected: (_) => _selectCurrency(currency),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: _periods.map((period) {
                            final isSelected = period == _selectedPeriod;
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: ChoiceChip(
                                label: Text(period, style: TextStyle(color: isSelected ? Colors.black : Colors.white)),
                                selected: isSelected,
                                selectedColor: const Color(0xFF7BD0FF),
                                backgroundColor: const Color(0xFF122131),
                                onSelected: (_) => _selectPeriod(period),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 240,
                          child: CustomPaint(
                            painter: _TrendGraphPainter(
                              points,
                              labels,
                              accentColor,
                            ),
                            child: Container(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: highlightColor, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('PLUS BAS (7j)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          const SizedBox(height: 10),
                          Text(current['low'] as String, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: highlightColor, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('PLUS HAUT (7j)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                          const SizedBox(height: 10),
                          Text(current['high'] as String, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(24)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Analyse Prédictive', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text(
                        current['text'] as String,
                        style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendGraphPainter extends CustomPainter {
  final List<double> points;
  final List<String> labels;
  final Color lineColor;

  _TrendGraphPainter(this.points, this.labels, this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = const Color(0xFF071523);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(24)), backgroundPaint);

    final axisPaint = Paint()..color = Colors.white24..strokeWidth = 1.4;
    final gridPaint = Paint()..color = Colors.white10..strokeWidth = 1;

    final origin = Offset(40, size.height - 32);
    final xEnd = Offset(size.width - 12, size.height - 32);
    final yEnd = Offset(40, 16);

    canvas.drawLine(origin, xEnd, axisPaint);
    canvas.drawLine(origin, yEnd, axisPaint);

    final minValue = points.reduce((a, b) => a < b ? a : b);
    final maxValue = points.reduce((a, b) => a > b ? a : b);
    final range = (maxValue - minValue).clamp(0.0001, double.infinity);

    for (var i = 0; i <= 4; i++) {
      final dy = origin.dy - (origin.dy - yEnd.dy) * i / 4;
      canvas.drawLine(Offset(origin.dx, dy), Offset(xEnd.dx, dy), gridPaint);
      final labelValue = (minValue + range * (4 - i) / 4).toStringAsFixed(2);
      _drawText(canvas, labelValue, Offset(origin.dx - 34, dy - 8), 10, Colors.white54);
    }

    final chartWidth = xEnd.dx - origin.dx;
    final chartHeight = origin.dy - yEnd.dy;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = origin.dx + chartWidth * i / (points.length - 1);
      final y = origin.dy - chartHeight * ((points[i] - minValue) / range);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = lineColor;
    for (var i = 0; i < points.length; i++) {
      final x = origin.dx + chartWidth * i / (points.length - 1);
      final y = origin.dy - chartHeight * points[i];
      canvas.drawCircle(Offset(x, y), 5, dotPaint);
    }

    for (var i = 0; i < labels.length; i++) {
      final x = origin.dx + chartWidth * i / (labels.length - 1);
      _drawText(canvas, labels[i], Offset(x - 14, origin.dy + 10), 10, Colors.white54);
    }

    _drawText(canvas, 'Temps', Offset((origin.dx + xEnd.dx) / 2 - 18, size.height - 10), 11, Colors.white70);
    _drawText(canvas, 'Valeur', Offset(6, (origin.dy + yEnd.dy) / 2 - 8), 11, Colors.white70, rotate: -90);
  }

  void _drawText(Canvas canvas, String text, Offset offset, double size, Color color, {double rotate = 0}) {
    final span = TextSpan(text: text, style: TextStyle(color: color, fontSize: size));
    final tp = TextPainter(text: span, textAlign: TextAlign.left, textDirection: TextDirection.ltr);
    tp.layout();
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    if (rotate != 0) canvas.rotate(rotate * 3.14159 / 180);
    tp.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
