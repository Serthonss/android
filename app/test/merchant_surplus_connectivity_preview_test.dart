import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/discovery/home_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_editor_page.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import 'helpers/font_test_utils.dart';

const _menu = 'Opsi pratinjau toko';
const _load = 'Simulasi surplus memuat';
const _offline = 'Simulasi surplus offline';
const _progress = 'Memuat daftar contoh…';
const _draft = 'Buat draf offline';
const _resume = 'Lanjutkan draf tersimpan';
const _sample = 'Croissant isi krim';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  testWidgets(
    'real merchant menu opens loading and returns to the original list',
    (tester) async {
      _viewport(tester, 390);
      await _openFromHome(tester);
      await _simulate(tester, _load);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text(_progress), findsOneWidget);
      expect(find.text(_sample), findsNothing);
      final add = find.widgetWithText(FilledButton, 'Tambah makanan');
      await _show(tester, add);
      expect(add.hitTestable(), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.text(_sample), findsOneWidget);
    },
  );

  testWidgets('loading can be closed without leaving a timer behind', (
    tester,
  ) async {
    await _openFromHome(tester);
    await _simulate(tester, _load);
    expect(find.text(_progress), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SurplusPage), findsOneWidget);
    expect(find.text(_progress), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'offline is read-only and retry merely simulates the loading view',
    (tester) async {
      _viewport(tester, 390);
      await _openFromHome(tester);
      await _simulate(tester, _offline);
      expect(find.text('Simulasi offline'), findsOneWidget);
      expect(find.text('Data contoh, bukan stok terbaru.'), findsOneWidget);
      expect(find.text('3 tersedia · contoh'), findsOneWidget);
      expect(find.text('5 tersedia · contoh'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsNWidgets(2));
      expect(find.byType(Image), findsNothing);
      expect(find.byType(PopupMenuButton), findsNothing);
      expect(find.text(_resume), findsNothing);

      await _tap(tester, find.text('Coba lagi'));
      expect(find.text(_progress), findsOneWidget);
      expect(find.text('3 tersedia · contoh'), findsNothing);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.text(_sample), findsOneWidget);
      expect(find.text('Simulasi offline'), findsNothing);
    },
  );

  testWidgets(
    'offline draft opens real editor and only resumes an explicit save',
    (tester) async {
      _viewport(tester, 390);
      await _openFromHome(tester);
      await _simulate(tester, _offline);
      final draft = find.text(_draft);
      await _tap(tester, draft);
      expect(find.byType(MerchantOfferEditorPage), findsOneWidget);
      await _editorBack(tester);
      expect(find.text(_resume), findsNothing);

      await _tap(tester, draft);
      final name = find.byType(TextFormField).first;
      await _show(tester, name);
      await tester.enterText(name, 'Roti offline contoh');
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Simpan draf').first);
      await _editorBack(tester);
      expect(find.text('Simulasi offline'), findsOneWidget);
      await _tap(tester, find.text(_resume));
      expect(find.text('Roti offline contoh'), findsOneWidget);
      await _editorBack(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Lihat pratinjau untuk toko'));
      await _simulate(tester, _offline);
      expect(find.text(_resume), findsNothing);
    },
  );

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('both views at width $width and text scale 1.6', (
      tester,
    ) async {
      _viewport(tester, width, height: width == 320 ? 640 : 790);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _localizedSurplus(tester, const Locale('id'));
      final semantics = tester.ensureSemantics();
      try {
        await _simulate(tester, _offline);
        final draft = find.widgetWithText(FilledButton, _draft);
        await _show(tester, draft);
        expect(draft.hitTestable(), findsOneWidget);
        expect(tester.getSize(draft).height, greaterThanOrEqualTo(48));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        final retry = find.text('Coba lagi');
        await _show(tester, retry, step: -160);
        await _tap(tester, retry);
        expect(find.text(_progress), findsOneWidget);
        final add = find.widgetWithText(FilledButton, 'Tambah makanan');
        await _show(tester, add);
        expect(add.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
      } finally {
        semantics.dispose();
      }
    });
  }

  for (final (locale, menu, load, offline, loadingLabel, offlineLabel) in [
    (
      const Locale('en'),
      'Merchant preview options',
      'Simulate surplus loading',
      'Simulate offline surplus',
      'Loading the sample list…',
      'Offline simulation',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '商家预览选项',
      '模拟加载余量',
      '模拟离线余量',
      '正在加载示例列表…',
      '离线模拟',
    ),
  ]) {
    testWidgets('both connectivity previews localize to $locale', (
      tester,
    ) async {
      await _localizedSurplus(tester, locale);
      await _simulate(tester, load, menu: menu);
      expect(find.text(loadingLabel), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await _simulate(tester, offline, menu: menu);
      expect(find.text(offlineLabel), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _openFromHome(WidgetTester tester) async {
  await tester.pumpWidget(const PanganKitaApp());
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .pushNamed<void>(AppRoutes.home)
      .ignore();
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Lihat pratinjau untuk toko'));
  expect(find.byType(SurplusPage), findsOneWidget);
}

Future<void> _localizedSurplus(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: PanganKitaTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const SurplusPage(),
    ),
  );
  await tester.pumpAndSettle();
}

void _viewport(WidgetTester tester, double width, {double height = 850}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _simulate(
  WidgetTester tester,
  String entry, {
  String menu = _menu,
}) async {
  await _tap(tester, find.byTooltip(menu));
  await _tap(tester, find.text(entry));
}

Future<void> _editorBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _show(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _show(
  WidgetTester tester,
  Finder target, {
  double step = 160,
}) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      step,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}
