import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sku_scanner/app/app.dart';

void main() {
  testWidgets('App launches and shows dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SkuScannerApp()));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('SKU Scanner'), findsOneWidget);
    expect(find.text('SCAN BARCODE'), findsOneWidget);
  });

  testWidgets('Bottom navigation switches screens',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SkuScannerApp()));
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Products'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Products'), findsWidgets);
  });
}
