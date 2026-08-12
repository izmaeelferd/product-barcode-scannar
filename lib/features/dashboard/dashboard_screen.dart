import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/services/providers.dart';
import '../../widgets/stat_card.dart';
import '../export/export_screen.dart';
import '../products/products_screen.dart';
import '../scanner/scanner_screen.dart';
import '../sessions/sessions_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final todayCountAsync = ref.watch(todayScanCountProvider);
    final duplicateCountAsync = ref.watch(duplicateCountProvider);
    final currentSession = ref.watch(currentSessionProvider);

    final totalProducts = productsAsync.value?.length ?? 0;
    final todayScans = todayCountAsync.value ?? 0;
    final duplicates = duplicateCountAsync.value ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'SKU Scanner',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkNavy),
            ),
            const SizedBox(height: 4),
            const Text('Barcode → SKU → Excel',
                style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                    child: StatCard(
                        value: '$totalProducts', label: 'Total\nProducts')),
                const SizedBox(width: 12),
                Expanded(
                    child: StatCard(
                        value: '$todayScans', label: "Today's\nScans")),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: StatCard(
                        value: currentSession, label: 'Current\nSession')),
                const SizedBox(width: 12),
                Expanded(
                    child: StatCard(
                        value: '$duplicates', label: 'Duplicate\nCount')),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              icon: const Icon(Icons.qr_code_scanner, size: 26),
              label: const Text('SCAN BARCODE'),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(64)),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ScannerScreen()),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.inventory_2_outlined),
                    label: const Text('PRODUCTS'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProductsScreen()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.ios_share),
                    label: const Text('EXPORT'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ExportScreen()),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.folder_copy_outlined),
              label: const Text('SESSIONS'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SessionsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
