import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/services/providers.dart';
import '../../database/models/product.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _exporting = false;
  final Set<int> _selectedIds = {};
  bool _selectMode = false;

  Future<void> _export(List<Product> products) async {
    if (products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No products to export.')),
      );
      return;
    }

    setState(() => _exporting = true);
    try {
      final settings = ref.read(settingsProvider).value;
      final file = await ref
          .read(excelServiceProvider)
          .generateReport(products, settings: settings);
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'SKU Scanner Export',
        text: 'Barcode SKU report attached.',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not generate export. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final currentSession = ref.watch(currentSessionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Export Excel')),
      body: productsAsync.when(
        data: (products) {
          final sessionProducts =
              products.where((p) => p.sessionName == currentSession).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const Icon(Icons.grid_on, color: Colors.blue),
                  title: const Text('EXPORT ALL',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${products.length} products'),
                  onTap: _exporting ? null : () => _export(products),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const Icon(Icons.folder_open, color: Colors.blue),
                  title: const Text('EXPORT CURRENT SESSION',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                      '$currentSession • ${sessionProducts.length} products'),
                  onTap: _exporting ? null : () => _export(sessionProducts),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const Icon(Icons.checklist, color: Colors.blue),
                  title: const Text('EXPORT SELECTED',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${_selectedIds.length} selected'),
                  onTap: () => setState(() => _selectMode = !_selectMode),
                ),
              ),
              if (_selectMode) ...[
                const SizedBox(height: 16),
                ...products.map((p) => CheckboxListTile(
                      value: _selectedIds.contains(p.id),
                      title: Text(p.sku),
                      subtitle: Text(p.barcode),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedIds.add(p.id!);
                          } else {
                            _selectedIds.remove(p.id);
                          }
                        });
                      },
                    )),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _exporting || _selectedIds.isEmpty
                      ? null
                      : () => _export(products
                          .where((p) => _selectedIds.contains(p.id))
                          .toList()),
                  child: const Text('EXPORT SELECTED PRODUCTS'),
                ),
              ],
              if (_exporting) ...[
                const SizedBox(height: 20),
                const Center(child: CircularProgressIndicator()),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Could not load products.')),
      ),
    );
  }
}
