import 'package:flutter/material.dart';
import 'screens/convert_screen.dart';
import 'screens/trends_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/history_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = ThemeData.dark();
    return MaterialApp(
      title: 'FX Pro',
       debugShowCheckedModeBanner: false,
      theme: dark.copyWith(
        colorScheme: dark.colorScheme.copyWith(primary: const Color(0xFF0A84FF)),
        scaffoldBackgroundColor: const Color(0xFF071827),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeRoot(),
        '/history': (context) => const HistoryScreen(),
      },
    );
  }
}

class HomeRoot extends StatefulWidget {
  const HomeRoot({super.key});

  @override
  State<HomeRoot> createState() => _HomeRootState();
}

class _HomeRootState extends State<HomeRoot> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    ConvertScreen(),
    TrendsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF04121A),
        selectedItemColor: const Color(0xFF67E8A4),
        unselectedItemColor: Colors.white70,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'Convert'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Trends'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
