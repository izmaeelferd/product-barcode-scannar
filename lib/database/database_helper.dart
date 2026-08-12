import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_utils.dart';
import 'models/product.dart';
import 'models/scan_session.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  /// Testing hook: when set, skips path_provider/openDatabase and uses this instead.
  @visibleForTesting
  static Database? testDatabaseOverride;

  Database? _db;

  Future<Database> get database async {
    if (testDatabaseOverride != null) return testDatabaseOverride!;
    _db ??= await _initDb();
    return _db!;
  }

  Future<String> databasePath() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return join(docsDir.path, AppConstants.dbName);
  }

  Future<Database> _initDb() async {
    final path = await databasePath();
    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) => createSchema(db),
    );
  }

  @visibleForTesting
  static Future<void> createSchema(Database db) async {
    {
      await db.execute('''
          CREATE TABLE ${AppConstants.sessionsTable} (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            created_at TEXT NOT NULL
          )
        ''');

      await db.execute('''
          CREATE TABLE ${AppConstants.productsTable} (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            barcode TEXT NOT NULL,
            sku TEXT NOT NULL,
            product_name TEXT,
            session_name TEXT NOT NULL,
            created_at TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

      await db.execute(
          'CREATE INDEX idx_products_barcode ON ${AppConstants.productsTable} (barcode)');
      await db.execute(
          'CREATE INDEX idx_products_sku ON ${AppConstants.productsTable} (sku)');
      await db.execute(
          'CREATE INDEX idx_products_name ON ${AppConstants.productsTable} (product_name)');
      await db.execute(
          'CREATE INDEX idx_products_session ON ${AppConstants.productsTable} (session_name)');
    }
  }

  // ---------------- Products ----------------

  Future<Product?> findByBarcode(String barcode) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.productsTable,
      where: 'barcode = ?',
      whereArgs: [barcode],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<int> insertProduct(Product product) async {
    final db = await database;
    await ensureSession(product.sessionName);
    return db.insert(AppConstants.productsTable, product.toMap()..remove('id'));
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    await ensureSession(product.sessionName);
    return db.update(
      AppConstants.productsTable,
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return db
        .delete(AppConstants.productsTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final rows =
        await db.query(AppConstants.productsTable, orderBy: 'created_at DESC');
    return rows.map(Product.fromMap).toList();
  }

  Future<List<Product>> getProductsBySession(String sessionName) async {
    final db = await database;
    final rows = await db.query(
      AppConstants.productsTable,
      where: 'session_name = ?',
      whereArgs: [sessionName],
      orderBy: 'created_at DESC',
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<List<Product>> searchProducts(String query) async {
    final db = await database;
    final like = '%$query%';
    final rows = await db.query(
      AppConstants.productsTable,
      where: 'sku LIKE ? OR barcode LIKE ? OR product_name LIKE ?',
      whereArgs: [like, like, like],
      orderBy: 'created_at DESC',
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<int> countTotalProducts() async {
    final db = await database;
    final result = await db
        .rawQuery('SELECT COUNT(*) as c FROM ${AppConstants.productsTable}');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> countTodayScans() async {
    final db = await database;
    final today = AppDateUtils.fileDate(DateTime.now());
    final result = await db.rawQuery(
      "SELECT COUNT(*) as c FROM ${AppConstants.productsTable} WHERE substr(created_at, 1, 10) = ?",
      [today],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ---------------- Sessions ----------------

  Future<void> ensureSession(String name) async {
    final db = await database;
    final existing = await db.query(
      AppConstants.sessionsTable,
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );
    if (existing.isEmpty) {
      await db.insert(AppConstants.sessionsTable, {
        'name': name,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<int> createSession(String name) async {
    final db = await database;
    return db.insert(AppConstants.sessionsTable, {
      'name': name,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> renameSession(String oldName, String newName) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        AppConstants.sessionsTable,
        {'name': newName},
        where: 'name = ?',
        whereArgs: [oldName],
      );
      await txn.update(
        AppConstants.productsTable,
        {'session_name': newName},
        where: 'session_name = ?',
        whereArgs: [oldName],
      );
    });
  }

  Future<void> deleteSession(String name) async {
    final db = await database;
    await db.delete(AppConstants.sessionsTable,
        where: 'name = ?', whereArgs: [name]);
  }

  Future<List<ScanSession>> getAllSessions() async {
    final db = await database;
    final rows =
        await db.query(AppConstants.sessionsTable, orderBy: 'created_at DESC');
    return rows.map(ScanSession.fromMap).toList();
  }

  // ---------------- Maintenance ----------------

  Future<void> deleteAllData() async {
    final db = await database;
    await db.delete(AppConstants.productsTable);
    await db.delete(AppConstants.sessionsTable);
  }

  Future<String> backupDatabase() async {
    final db = await database;
    await db.rawQuery('PRAGMA wal_checkpoint(FULL)');
    final srcPath = await databasePath();
    final docsDir = await getApplicationDocumentsDirectory();
    final backupName =
        'sku_scanner_backup_${AppDateUtils.fileDate(DateTime.now())}.db';
    final destPath = join(docsDir.path, backupName);
    await File(srcPath).copy(destPath);
    return destPath;
  }

  Future<void> restoreDatabase(String backupFilePath) async {
    await close();
    final destPath = await databasePath();
    await File(backupFilePath).copy(destPath);
    _db = null;
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
