import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_editor_page.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import 'helpers/font_test_utils.dart';

const _menu = 'Opsi pratinjau toko';
const _entry = 'Simulasi surplus kosong';
const _title = 'Belum ada penawaran aktif';
const _add = 'Tambah makanan';
const _resume = 'Lanjutkan draf tersimpan';
const _save = 'Simpan draf';
const _sample = 'Croissant isi krim';
const _noDraft = 'Belum ada draf tersimpan di sesi pratinjau ini.';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  testWidgets('merchant empty preview does not change the normal sample list', (
    tester,
  ) async {
    _setViewport(tester, 390);
    await _openMerchantFromHome(tester);
    expect(find.text(_sample), findsOneWidget);
    expect(find.text(_title), findsNothing);

    await _openEmpty(tester);
    expect(find.text(_title), findsOneWidget);
    expect(find.text(_sample), findsNothing);
    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    final page = find.byType(SurplusPage);
    expect(
      ModalRoute.of(tester.element(page))?.settings.name,
      AppRoutes.merchantSurplusPreview,
    );

    await _reveal(tester, find.text(_noDraft));
    expect(find.text(_noDraft), findsOneWidget);
    expect(find.text(_resume), findsNothing);
    final draftTab = find.widgetWithText(TextButton, 'Draf');
    await _reveal(tester, draftTab);
    expect(tester.widget<TextButton>(draftTab).onPressed, isNull);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.text(_sample), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SurplusPage), findsNothing);
    expect(find.text('Lihat pratinjau untuk toko'), findsOneWidget);
  });

  testWidgets(
    'real Add Food and Resume use only an explicitly saved session draft',
    (tester) async {
      _setViewport(tester, 390);
      await _openMerchantFromHome(tester);
      await _openEmpty(tester);
      expect(find.text(_resume), findsNothing);

      await _tap(tester, find.widgetWithText(FilledButton, _add));
      final editor = find.byType(MerchantOfferEditorPage);
      expect(
        ModalRoute.of(tester.element(editor))?.settings.name,
        AppRoutes.merchantOfferEditorPreview,
      );
      await _setName(tester, 'Draf simulasi tersimpan');
      await _tap(tester, find.text(_save));
      await _editorBack(tester);
      final saved = find.widgetWithText(OutlinedButton, _resume);
      await _reveal(tester, saved);
      expect(saved.hitTestable(), findsOneWidget);
      expect(find.text(_noDraft), findsNothing);

      await _tap(tester, saved);
      await _reveal(tester, find.text('Draf simulasi tersimpan'));
      expect(find.text('Draf simulasi tersimpan'), findsOneWidget);
      await _editorBack(tester);

      await _tap(tester, find.widgetWithText(FilledButton, _add));
      await _reveal(tester, find.text(_sample));
      expect(find.text(_sample), findsOneWidget);
      expect(find.text('Draf simulasi tersimpan'), findsNothing);
      await _setName(tester, 'Isian baru tanpa simpan');
      await _editorBack(tester);

      await _tap(tester, saved);
      await _reveal(tester, find.text('Draf simulasi tersimpan'));
      expect(find.text('Draf simulasi tersimpan'), findsOneWidget);
      expect(find.text('Isian baru tanpa simpan'), findsNothing);
      await _editorBack(tester);

      await _tap(tester, find.widgetWithText(FilledButton, _add));
      await _setName(tester, 'Draf baru disimpan dengan sengaja');
      await _tap(tester, find.text(_save));
      await _editorBack(tester);
      await _tap(tester, saved);
      await _reveal(tester, find.text('Draf baru disimpan dengan sengaja'));
      expect(find.text('Draf baru disimpan dengan sengaja'), findsOneWidget);
      expect(find.text('Draf simulasi tersimpan'), findsNothing);
    },
  );

  testWidgets('closed tab returns to the normal Surplus closed view', (
    tester,
  ) async {
    _setViewport(tester, 390);
    await _pump(tester);
    await _openEmpty(tester);

    await _tap(tester, find.widgetWithText(TextButton, 'Ditutup'));
    expect(find.text(_title), findsNothing);
    final closed = find.text('Belum ada penawaran ditutup dalam contoh ini');
    await _reveal(tester, closed);
    expect(closed, findsOneWidget);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('empty merchant preview fits $width at 1.6× text', (
      tester,
    ) async {
      _setViewport(tester, width);
      await _pump(tester, scale: 1.6);
      await _openEmpty(tester);

      final heading = tester.renderObject<RenderParagraph>(
        find.text('Kelola surplus'),
      );
      expect(heading.didExceedMaxLines, isFalse);
      final add = find.widgetWithText(FilledButton, _add);
      await _reveal(tester, add);
      expect(add.hitTestable(), findsOneWidget);
      expect(tester.getSize(add).height, greaterThanOrEqualTo(48));
      await _reveal(tester, find.text(_noDraft));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(_noDraft))
            .didExceedMaxLines,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, menu, entry, title, action, nav) in [
    (
      const Locale('en'),
      'Merchant preview options',
      'Simulate empty surplus',
      'No active offers',
      'Add food',
      'Offers',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '商家预览选项',
      '模拟余量空状态',
      '暂无进行中的优惠',
      '添加食物',
      '余量',
    ),
  ]) {
    testWidgets('empty merchant preview localizes to $locale', (tester) async {
      await _pump(tester, locale: locale);
      await _tap(tester, find.byTooltip(menu));
      await _tap(tester, find.text(entry));
      expect(find.text(title), findsOneWidget);
      expect(find.text(nav), findsOneWidget);
      final add = find.widgetWithText(FilledButton, action);
      await _reveal(tester, add);
      expect(add.hitTestable(), findsOneWidget);
    });
  }
}

Future<void> _openMerchantFromHome(WidgetTester tester) async {
  await tester.pumpWidget(const PanganKitaApp());
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .pushNamed<void>(AppRoutes.home)
      .ignore();
  await tester.pumpAndSettle();
  await _tap(tester, find.text('Lihat pratinjau untuk toko'));
}

Future<void> _openEmpty(WidgetTester tester) async {
  await _tap(tester, find.byTooltip(_menu));
  await _tap(tester, find.text(_entry));
}

Future<void> _setName(WidgetTester tester, String name) async {
  final field = find.byType(TextFormField).first;
  await _reveal(tester, field);
  await tester.enterText(field, name);
  await tester.pumpAndSettle();
}

Future<void> _editorBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void _setViewport(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 830);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('id'),
  double scale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    locale: locale,
    theme: PanganKitaTheme.light,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child ?? const SizedBox.shrink(),
    ),
    home: const SurplusPage(),
  ),
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _reveal(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      180,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}
