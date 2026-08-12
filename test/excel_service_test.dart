import 'dart:io';

import 'package:excel/excel.dart' as xls;
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:sku_scanner/core/services/excel_service.dart';
import 'package:sku_scanner/database/models/product.dart';

class _FakePathProviderPlatform extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    final dir = Directory('.dart_tool/test_docs');
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir.path;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  test('generates a real xlsx file with SKU and barcode stored as text',
      () async {
    final now = DateTime(2026, 8, 12, 10, 42);
    final products = [
      Product(
        barcode: '6291234567890',
        sku: 'AW-1025',
        productName: 'Kids Study Table',
        sessionName: 'August Stock',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    final file = await ExcelService().generateReport(products);
    expect(await file.exists(), isTrue);

    final bytes = await file.readAsBytes();
    final workbook = xls.Excel.decodeBytes(bytes);
    final sheet = workbook['Barcode SKU Report'];

    final skuCell =
        sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1));
    final barcodeCell =
        sheet.cell(xls.CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 1));

    expect(skuCell.value, isA<xls.TextCellValue>());
    expect(barcodeCell.value, isA<xls.TextCellValue>());
    expect((barcodeCell.value as xls.TextCellValue).value.toString(),
        '6291234567890');

    await file.delete();
  });
}
