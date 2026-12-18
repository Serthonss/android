import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/features/discovery/home_page.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';

void main() {
  testWidgets('merchant surplus preview separates its sample tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SurplusPage()));

    expect(find.text('Croissant isi krim'), findsOneWidget);
    expect(find.text('Pratinjau toko · data dan stok contoh'), findsOneWidget);

    await tester.tap(find.text('Draf (1)'));
    await tester.pumpAndSettle();
    expect(find.text('1 draf contoh · belum dapat diedit'), findsOneWidget);
    expect(find.text('Croissant isi krim'), findsNothing);

    await tester.tap(find.text('Ditutup'));
    await tester.pumpAndSettle();
    expect(find.text('Croissant isi krim'), findsOneWidget);
    final action = find.text('Tawarkan lagi');
    if (action.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        action,
        150,
        scrollable: find.byType(Scrollable).first,
      );
    }
    expect(action, findsOneWidget);
    expect(find.text('Penawaran lama · contoh'), findsOneWidget);
  });

  testWidgets('Home opens the separate merchant preview', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: const HomePage(),
        routes: {
          AppRoutes.merchantSurplusPreview: (context) => const SurplusPage(),
        },
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Lihat pratinjau untuk toko'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Lihat pratinjau untuk toko'));
    await tester.pumpAndSettle();
    expect(find.text('Kelola surplus'), findsOneWidget);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('merchant preview fits $width with larger text', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: SurplusPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
