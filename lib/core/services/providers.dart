import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../database/database_helper.dart';
import '../../database/models/product.dart';
import '../../database/models/scan_session.dart';
import '../utils/date_utils.dart';
import 'excel_service.dart';
import 'settings_service.dart';

final databaseHelperProvider =
    Provider<DatabaseHelper>((ref) => DatabaseHelper.instance);
final excelServiceProvider = Provider<ExcelService>((ref) => ExcelService());
final settingsServiceProvider =
    Provider<SettingsService>((ref) => SettingsService());

final settingsProvider =
    AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() => ref.read(settingsServiceProvider).load();

  Future<void> updateSettings(AppSettings settings) async {
    state = AsyncValue.data(settings);
    await ref.read(settingsServiceProvider).save(settings);
  }
}

final productsProvider = AsyncNotifierProvider<ProductsNotifier, List<Product>>(
    ProductsNotifier.new);

class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() =>
      ref.read(databaseHelperProvider).getAllProducts();

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(
        await ref.read(databaseHelperProvider).getAllProducts());
  }

  Future<Product?> findByBarcode(String barcode) {
    return ref.read(databaseHelperProvider).findByBarcode(barcode);
  }

  Future<void> addProduct(Product product) async {
    await ref.read(databaseHelperProvider).insertProduct(product);
    await refresh();
    ref.invalidate(sessionsProvider);
  }

  Future<void> editProduct(Product product) async {
    await ref.read(databaseHelperProvider).updateProduct(
          product.copyWith(updatedAt: DateTime.now()),
        );
    await refresh();
    ref.invalidate(sessionsProvider);
  }

  Future<void> deleteProduct(int id) async {
    await ref.read(databaseHelperProvider).deleteProduct(id);
    await refresh();
  }

  Future<List<Product>> search(String query) {
    if (query.trim().isEmpty) {
      return ref.read(databaseHelperProvider).getAllProducts();
    }
    return ref.read(databaseHelperProvider).searchProducts(query.trim());
  }
}

final sessionsProvider =
    AsyncNotifierProvider<SessionsNotifier, List<ScanSession>>(
        SessionsNotifier.new);

class SessionsNotifier extends AsyncNotifier<List<ScanSession>> {
  @override
  Future<List<ScanSession>> build() =>
      ref.read(databaseHelperProvider).getAllSessions();

  Future<void> refresh() async {
    state = AsyncValue.data(
        await ref.read(databaseHelperProvider).getAllSessions());
  }

  Future<void> createSession(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await ref.read(databaseHelperProvider).createSession(trimmed);
    await refresh();
  }

  Future<void> renameSession(String oldName, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    await ref.read(databaseHelperProvider).renameSession(oldName, trimmed);
    await refresh();
    ref.invalidate(productsProvider);
    final current = ref.read(currentSessionProvider);
    if (current == oldName) {
      ref.read(currentSessionProvider.notifier).state = trimmed;
    }
  }

  Future<void> deleteSession(String name) async {
    await ref.read(databaseHelperProvider).deleteSession(name);
    await refresh();
  }
}

/// Currently active scanning session, defaults to today's auto session.
final currentSessionProvider = StateProvider<String>(
    (ref) => AppDateUtils.defaultSessionName(DateTime.now()));

final duplicateCountProvider = FutureProvider<int>((ref) async {
  final products = await ref.watch(productsProvider.future);
  final seen = <String>{};
  var duplicates = 0;
  for (final product in products) {
    if (!seen.add(product.barcode)) {
      duplicates++;
    }
  }
  return duplicates;
});

final todayScanCountProvider = FutureProvider<int>((ref) async {
  final products = await ref.watch(productsProvider.future);
  final now = DateTime.now();
  return products.where((p) => AppDateUtils.isSameDay(p.createdAt, now)).length;
});
