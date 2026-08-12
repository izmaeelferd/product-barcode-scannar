import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sku_scanner/database/database_helper.dart';
import 'package:sku_scanner/database/models/product.dart';

Product _sampleProduct({
  String barcode = '6291234567890',
  String sku = 'AW-1025',
  String? name = 'Kids Study Table',
  String session = 'August Stock',
}) {
  final now = DateTime.now();
  return Product(
    barcode: barcode,
    sku: sku,
    productName: name,
    sessionName: session,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  sqfliteFfiInit();
  late DatabaseHelper helper;

  setUp(() async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await DatabaseHelper.createSchema(db);
    DatabaseHelper.testDatabaseOverride = db;
    helper = DatabaseHelper.instance;
  });

  tearDown(() async {
    await DatabaseHelper.testDatabaseOverride?.close();
    DatabaseHelper.testDatabaseOverride = null;
  });

  group('Product CRUD', () {
    test('insert and retrieve a product', () async {
      await helper.insertProduct(_sampleProduct());
      final products = await helper.getAllProducts();
      expect(products.length, 1);
      expect(products.first.sku, 'AW-1025');
    });

    test('edit an existing product', () async {
      await helper.insertProduct(_sampleProduct());
      final inserted = (await helper.getAllProducts()).first;
      await helper.updateProduct(inserted.copyWith(sku: 'AW-9999'));
      final updated = (await helper.getAllProducts()).first;
      expect(updated.sku, 'AW-9999');
    });

    test('delete a product', () async {
      await helper.insertProduct(_sampleProduct());
      final inserted = (await helper.getAllProducts()).first;
      await helper.deleteProduct(inserted.id!);
      expect(await helper.getAllProducts(), isEmpty);
    });
  });

  group('Duplicate barcode detection', () {
    test('finds an existing product by barcode', () async {
      await helper.insertProduct(_sampleProduct(barcode: '111'));
      final found = await helper.findByBarcode('111');
      expect(found, isNotNull);
      expect(found!.sku, 'AW-1025');
    });

    test('returns null when barcode is not scanned yet', () async {
      final found = await helper.findByBarcode('does-not-exist');
      expect(found, isNull);
    });
  });

  group('Search', () {
    test('search matches sku, barcode, and product name', () async {
      await helper.insertProduct(
          _sampleProduct(barcode: '111', sku: 'AW-1', name: 'Table'));
      await helper.insertProduct(
          _sampleProduct(barcode: '222', sku: 'AW-2', name: 'Chair'));

      expect((await helper.searchProducts('AW-1')).length, 1);
      expect((await helper.searchProducts('222')).length, 1);
      expect((await helper.searchProducts('Chair')).length, 1);
      expect((await helper.searchProducts('AW-')).length, 2);
    });
  });

  group('Session filtering', () {
    test('filters products by session name', () async {
      await helper
          .insertProduct(_sampleProduct(barcode: '1', session: 'Session A'));
      await helper
          .insertProduct(_sampleProduct(barcode: '2', session: 'Session B'));

      final sessionA = await helper.getProductsBySession('Session A');
      expect(sessionA.length, 1);
      expect(sessionA.first.barcode, '1');
    });
  });
}
