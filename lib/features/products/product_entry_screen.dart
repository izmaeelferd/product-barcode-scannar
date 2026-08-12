import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/providers.dart';
import '../../core/utils/sku_validator.dart';
import '../../database/models/product.dart';

class ProductEntryScreen extends ConsumerStatefulWidget {
  final String barcode;

  const ProductEntryScreen({super.key, required this.barcode});

  @override
  ConsumerState<ProductEntryScreen> createState() => _ProductEntryScreenState();
}

class _ProductEntryScreenState extends ConsumerState<ProductEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _skuController = TextEditingController();
  final _nameController = TextEditingController();
  final _skuFocusNode = FocusNode();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_skuFocusNode);
    });
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _skuFocusNode.dispose();
    super.dispose();
  }

  Future<Product?> _checkDuplicate() {
    return ref.read(productsProvider.notifier).findByBarcode(widget.barcode);
  }

  Future<void> _save({required bool scanNext}) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final existing = await _checkDuplicate();
      if (existing != null) {
        if (!mounted) return;
        final action = await _showDuplicateDialog(existing);
        if (action == _DuplicateAction.cancel || action == null) {
          setState(() => _saving = false);
          return;
        }
        if (action == _DuplicateAction.editExisting) {
          await ref.read(productsProvider.notifier).editProduct(
                existing.copyWith(
                  sku: SkuValidator.normalize(_skuController.text),
                  productName: _nameController.text.trim().isEmpty
                      ? null
                      : _nameController.text.trim(),
                  sessionName: ref.read(currentSessionProvider),
                ),
              );
          if (!mounted) return;
          _finish(scanNext: scanNext);
          return;
        }
        // saveAsNew falls through below.
      }

      final now = DateTime.now();
      final product = Product(
        barcode: widget.barcode,
        sku: SkuValidator.normalize(_skuController.text),
        productName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
        sessionName: ref.read(currentSessionProvider),
        createdAt: now,
        updatedAt: now,
      );
      await ref.read(productsProvider.notifier).addProduct(product);
      if (!mounted) return;
      _finish(scanNext: scanNext);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not save product. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _finish({required bool scanNext}) {
    Navigator.of(context).pop(scanNext);
  }

  Future<_DuplicateAction?> _showDuplicateDialog(Product existing) {
    return showDialog<_DuplicateAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Barcode Already Scanned'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Barcode:'),
            Text(existing.barcode,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Existing SKU:'),
            Text(existing.sku,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Product:'),
            Text(existing.productName?.isNotEmpty == true
                ? existing.productName!
                : '—'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(_DuplicateAction.cancel),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop(_DuplicateAction.saveAsNew),
            child: const Text('SAVE AS NEW'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(context).pop(_DuplicateAction.editExisting),
            child: const Text('EDIT EXISTING'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Product')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Barcode',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                initialValue: widget.barcode,
                readOnly: true,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
              const SizedBox(height: 20),
              const Text('Our SKU',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _skuController,
                focusNode: _skuFocusNode,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(hintText: 'e.g. AW-1025'),
                validator: (value) => SkuValidator.validate(value ?? ''),
              ),
              const SizedBox(height: 20),
              Row(
                children: const [
                  Text('Product Name',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  SizedBox(width: 8),
                  Text('(Optional)', style: TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                decoration:
                    const InputDecoration(hintText: 'e.g. Kids Study Table'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saving ? null : () => _save(scanNext: true),
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('SAVE & SCAN NEXT'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _saving ? null : () => _save(scanNext: false),
                child: const Text('SAVE & FINISH'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _DuplicateAction { editExisting, saveAsNew, cancel }
