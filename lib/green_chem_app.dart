import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'product_list_page.dart';
import 'sales_page.dart';
import 'stats_page.dart';

class GreenChemApp extends StatefulWidget {
  const GreenChemApp({super.key});

  @override
  State<GreenChemApp> createState() => _GreenChemAppState();
}

class _GreenChemAppState extends State<GreenChemApp> {
  int _currentIndex = 0;

  final List<Widget> pages = const [
    ProductListPage(),
    SalesPage(),
    StatsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        backgroundColor: const Color(0xff2e7d32),
        selectedLabelStyle: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            label: 'المنتجات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sell_outlined),
            label: 'المبيعات',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'الإحصائيات',
          ),
        ],
      ),
    );
  }
}
