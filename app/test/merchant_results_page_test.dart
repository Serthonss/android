import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/features/merchant_preview/merchant_orders_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_results_page.dart';
import 'package:pangankita/i18n/i18n.dart';

void main() {
  testWidgets('Hasil shows unavailable metrics and opens merchant orders', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MerchantResultsPage(),
        routes: {
          AppRoutes.merchantOrdersPreview: (context) =>
              const MerchantOrdersPage(),
        },
      ),
    );

    expect(find.text('Hasil toko'), findsOneWidget);
    expect(find.text('Belum ada data'), findsNWidgets(3));
    expect(find.text('Belum ada pengambilan pada periode ini'), findsOneWidget);

    await tester.tap(find.text('Periode contoh · pilih rentang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Minggu').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lihat pesanan aktif'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat pesanan aktif'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan toko'), findsOneWidget);
  });

  testWidgets('merchant navigation opens Hasil from Pesanan', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MerchantOrdersPage(),
        routes: {
          AppRoutes.merchantResultsPreview: (context) =>
              const MerchantResultsPage(),
        },
      ),
    );

    await tester.tap(find.text('Hasil'));
    await tester.pumpAndSettle();
    expect(find.text('Hasil toko'), findsOneWidget);
  });

  for (final locale in const [
    Locale('en'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ]) {
    testWidgets('Hasil renders localized content and navigation in $locale', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MerchantResultsPage(),
        ),
      );
      final context = tester.element(find.byType(MerchantResultsPage));
      final strings = AppLocalizations.of(context)!;
      expect(find.text(strings.merchantResultsTitle), findsOneWidget);
      expect(find.text(strings.merchantNavResults), findsOneWidget);
      expect(find.text(strings.merchantResultsUnavailable), findsNWidgets(3));
      expect(find.text('Hasil'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('Hasil fits $width with larger text', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: MerchantResultsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
