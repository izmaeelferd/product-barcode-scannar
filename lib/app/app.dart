import 'package:flutter/material.dart';

import '../features/dashboard/dashboard_screen.dart';
import '../features/export/export_screen.dart';
import '../features/products/products_screen.dart';
import '../features/sessions/sessions_screen.dart';
import '../features/settings/settings_screen.dart';
import 'theme.dart';

class SkuScannerApp extends StatelessWidget {
  const SkuScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SKU Scanner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const RootShell(),
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _screens = [
    DashboardScreen(),
    ProductsScreen(),
    SessionsScreen(),
    ExportScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2),
              label: 'Products'),
          BottomNavigationBarItem(
              icon: Icon(Icons.folder_copy_outlined),
              activeIcon: Icon(Icons.folder_copy),
              label: 'Sessions'),
          BottomNavigationBarItem(
              icon: Icon(Icons.ios_share_outlined),
              activeIcon: Icon(Icons.ios_share),
              label: 'Export'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Settings'),
        ],
      ),
    );
  }
}
