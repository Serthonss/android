import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/discovery/home_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_surplus_icon.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import 'helpers/font_test_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);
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
    expect(
      find.text('Belum ada penawaran ditutup dalam contoh ini'),
      findsOneWidget,
    );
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

  testWidgets(
    'switches locale and exposes selected Surplus tabs and quantities',
    (tester) async {
      final locale = ValueNotifier(const Locale('id'));
      addTearDown(locale.dispose);
      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          ValueListenableBuilder<Locale>(
            valueListenable: locale,
            builder: (context, language, child) => MaterialApp(
              theme: PanganKitaTheme.light,
              locale: language,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const SurplusPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Aktif (2)'), findsOneWidget);
        expect(find.text('3 tersedia · 4 dipesan'), findsOneWidget);
        locale.value = const Locale('en');
        await tester.pumpAndSettle();
        expect(find.text('Manage surplus'), findsOneWidget);
        expect(find.text('Offers'), findsOneWidget);
        expect(find.text('Results'), findsOneWidget);
        expect(find.text('Active (2)'), findsOneWidget);
        expect(find.text('3 available · 4 reserved'), findsOneWidget);
        expect(find.text('Aktif (2)'), findsNothing);
        final drafts = find.text('Drafts (1)');
        await tester.ensureVisible(drafts);
        await tester.tap(drafts);
        await tester.pumpAndSettle();
        expect(
          find.text('1 sample draft · editing unavailable'),
          findsOneWidget,
        );
        expect(
          tester
              .getSemantics(find.bySemanticsLabel('Drafts (1)'))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          Tristate.isTrue,
        );
        locale.value = const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
        );
        await tester.pumpAndSettle();
        final zh = lookupAppLocalizations(locale.value);
        expect(find.text(zh.merchantSurplusDraftEmpty), findsOneWidget);
        final closed = find.text(zh.merchantSurplusClosedTab);
        await tester.ensureVisible(closed);
        await tester.tap(closed);
        await tester.pumpAndSettle();
        expect(find.text(zh.merchantSurplusClosedEmpty), findsOneWidget);
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
  );

  testWidgets('the 390 px sale badge stays beside the example prices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(theme: PanganKitaTheme.light, home: const SurplusPage()),
    );
    await tester.pumpAndSettle();
    final price = find.text('Rp15.000');
    final badge = find.text('Hemat 50%').first;
    expect(tester.getCenter(badge).dy, closeTo(tester.getCenter(price).dy, 2));
    expect(
      tester.getTopLeft(badge).dx,
      greaterThan(tester.getTopRight(price).dx),
    );
    expect(find.byType(MerchantSurplusIcon), findsWidgets);
    expect(find.byType(Image), findsNothing);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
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
