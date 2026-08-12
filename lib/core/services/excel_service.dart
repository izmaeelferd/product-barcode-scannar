import 'dart:io';

import 'package:excel/excel.dart' as xls;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../database/models/product.dart';
import '../utils/date_utils.dart';
import 'settings_service.dart';

class ExcelService {
  Future<File> generateReport(List<Product> products,
      {AppSettings? settings}) async {
    final effectiveSettings = settings ?? const AppSettings();
    final workbook = xls.Excel.createExcel();
    const sheetName = 'Barcode SKU Report';
    workbook.rename(workbook.getDefaultSheet()!, sheetName);
    final sheet = workbook[sheetName];

    final headerStyle = xls.CellStyle(
      bold: true,
      backgroundColorHex: xls.ExcelColor.fromHexString('#1D5CD1'),
      fontColorHex: xls.ExcelColor.fromHexString('#FFFFFF'),
      horizontalAlign: xls.HorizontalAlign.Center,
    );

    final textStyle = xls.CellStyle(numberFormat: xls.NumFormat.standard_0);

    final headers = <String>[
      'SKU',
      'Barcode',
      'Product Name',
      if (effectiveSettings.includeSessionInExport) 'Session',
      if (effectiveSettings.includeDateInExport) 'Scanned Date',
      if (effectiveSettings.includeTimeInExport) 'Scanned Time',
    ];

    for (var col = 0; col < headers.length; col++) {
      final cell = sheet
          .cell(xls.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 0));
      cell.value = xls.TextCellValue(headers[col]);
      cell.cellStyle = headerStyle;
    }

    for (var row = 0; row < products.length; row++) {
      final product = products[row];
      var col = 0;
      final rowIndex = row + 1;

      void writeText(String value) {
        final cell = sheet.cell(
          xls.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: rowIndex),
        );
        cell.value = xls.TextCellValue(value);
        cell.cellStyle = textStyle;
        col++;
      }

      writeText(product.sku);
      writeText(product.barcode);
      writeText(product.productName ?? '');
      if (effectiveSettings.includeSessionInExport) {
        writeText(product.sessionName);
      }
      if (effectiveSettings.includeDateInExport) {
        writeText(AppDateUtils.exportDate(product.createdAt));
      }
      if (effectiveSettings.includeTimeInExport) {
        writeText(AppDateUtils.exportTime(product.createdAt));
      }
    }

    sheet.setColumnWidth(0, 16);
    sheet.setColumnWidth(1, 20);
    sheet.setColumnWidth(2, 32);
    if (headers.length > 3) sheet.setColumnWidth(3, 20);
    if (headers.length > 4) sheet.setColumnWidth(4, 16);
    if (headers.length > 5) sheet.setColumnWidth(5, 14);

    final bytes = workbook.encode();
    if (bytes == null) {
      throw Exception('Failed to generate Excel file.');
    }

    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'Barcode_SKU_Report_${AppDateUtils.fileDate(DateTime.now())}.xlsx';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
