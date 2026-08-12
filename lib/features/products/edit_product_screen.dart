import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/providers.dart';
import '../../core/utils/sku_validator.dart';
import '../../database/models/product.dart';

class EditProductScreen extends ConsumerStatefulWidget {
  final Product product;

  const EditProductScreen({super.key, required this.product});

  @override
  ConsumerState<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends ConsumerState<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _skuController;
  late final TextEditingController _nameController;
  late String _sessionName;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _skuController = TextEditingController(text: widget.product.sku);
    _nameController =
        TextEditingController(text: widget.product.productName ?? '');
    _sessionName = widget.product.sessionName;
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(productsProvider.notifier).editProduct(
            widget.product.copyWith(
              sku: SkuValidator.normalize(_skuController.text),
              productName: _nameController.text.trim().isEmpty
                  ? null
                  : _nameController.text.trim(),
              sessionName: _sessionName,
            ),
          );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Could not save changes. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product')),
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
                initialValue: widget.product.barcode,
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
                textCapitalization: TextCapitalization.characters,
                validator: (value) => SkuValidator.validate(value ?? ''),
              ),
              const SizedBox(height: 20),
              const Text('Product Name',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(controller: _nameController),
              const SizedBox(height: 20),
              const Text('Session',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              sessionsAsync.when(
                data: (sessions) {
                  final names =
                      {_sessionName, ...sessions.map((s) => s.name)}.toList();
                  return DropdownButtonFormField<String>(
                    value: _sessionName,
                    items: names
                        .map((name) =>
                            DropdownMenuItem(value: name, child: Text(name)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _sessionName = value);
                    },
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('Could not load sessions'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('SAVE CHANGES'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
