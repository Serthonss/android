import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/features/discovery/home_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_example.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_management_page.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';
import 'package:pangankita/i18n/generated/app_localizations.dart';

void main() {
  testWidgets('real merchant entry handles sample pause, resume, and reset', (
    tester,
  ) async {
    await _openSurplus(tester);
    await _openOffer(tester);
    final page = find.byType(MerchantOfferManagementPage);
    expect(
      ModalRoute.of(tester.element(page))?.settings.name,
      AppRoutes.merchantOfferManagementPreview,
    );
    expect(find.text('Aktif (contoh)'), findsOneWidget);
    expect(find.text('Rp15.000'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(
      find.descendant(of: page, matching: find.byType(Image)),
      findsNothing,
    );

    await _tapText(tester, 'Jeda penawaran contoh');
    expect(find.text('Jeda penawaran contoh?'), findsOneWidget);
    await _tapText(tester, 'Batal');
    expect(find.text('Aktif (contoh)'), findsOneWidget);

    await _pauseExample(tester);
    expect(find.text('Dijeda (contoh)'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    final dismiss = find.byTooltip('Tutup pemberitahuan');
    await _show(tester, dismiss);
    await tester.tap(dismiss);
    await tester.pumpAndSettle();
    expect(find.text('Penawaran contoh dijeda'), findsNothing);
    expect(find.text('Dijeda (contoh)'), findsOneWidget);
    await _tapText(tester, 'Aktifkan kembali contoh');
    expect(find.text('Aktif (contoh)'), findsOneWidget);
    expect(find.text('Penawaran contoh aktif'), findsOneWidget);

    await _pauseExample(tester);
    await _tapText(tester, 'Kembali ke surplus');
    expect(find.byType(SurplusPage), findsOneWidget);
    expect(find.text('3 tersedia · 4 dipesan'), findsOneWidget);
    await _openOffer(tester);
    expect(find.text('Aktif (contoh)'), findsOneWidget);
    expect(find.text('Dijeda (contoh)'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the second menu opens its own offer and back retains Surplus', (
    tester,
  ) async {
    await _openSurplus(tester);
    await _openOffer(tester, index: 1);
    expect(find.text('Roti isi cokelat'), findsOneWidget);
    expect(find.text('Rp10.000'), findsOneWidget);
    expect(find.text('Rp20.000'), findsOneWidget);
    expect(find.text('Croissant isi krim'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SurplusPage), findsOneWidget);
  });

  testWidgets('invalid route arguments do not fabricate an offer', (
    tester,
  ) async {
    await _openHome(tester);
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed<void>(
          AppRoutes.merchantOfferManagementPreview,
          arguments: 'unknown offer',
        )
        .ignore();
    await tester.pumpAndSettle();
    expect(find.text('Contoh penawaran tidak tersedia.'), findsOneWidget);
    expect(find.text('Jeda penawaran contoh'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('offer actions are reachable at width $width and 1.6×', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(_localizedDetail(const Locale('id')));
      await tester.pumpAndSettle();

      final semantics = tester.ensureSemantics();
      try {
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await _pauseExample(tester);
        await _tapText(tester, 'Aktifkan kembali contoh');
        expect(tester.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    });
  }

  for (final (locale, title, pause) in [
    (const Locale('en'), 'Manage offer', 'Pause sample offer'),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '管理优惠',
      '暂停示例优惠',
    ),
  ]) {
    testWidgets('offer detail is localized in $locale', (tester) async {
      await tester.pumpWidget(_localizedDetail(locale));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      final button = find.text(pause);
      await _show(tester, button);
      expect(button.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _localizedDetail(Locale locale) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: const MerchantOfferManagementPage(
    example: MerchantOfferExample.croissant,
  ),
);

Future<void> _openHome(WidgetTester tester) async {
  await tester.pumpWidget(const PanganKitaApp());
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .pushNamed<void>(AppRoutes.home)
      .ignore();
  await tester.pumpAndSettle();
  expect(find.byType(HomePage), findsOneWidget);
  expect(find.text('Kelola penawaran'), findsNothing);
}

Future<void> _openSurplus(WidgetTester tester) async {
  await _openHome(tester);
  await _tapText(tester, 'Lihat pratinjau untuk toko');
  expect(find.byType(SurplusPage), findsOneWidget);
}

Future<void> _openOffer(WidgetTester tester, {int index = 0}) async {
  final menus = find.byType(PopupMenuButton<String>);
  if (menus.evaluate().length <= index) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
  final menu = menus.at(index);
  await _show(tester, menu);
  await tester.tap(menu);
  await tester.pumpAndSettle();
  await _tapText(tester, 'Kelola penawaran');
}

Future<void> _pauseExample(WidgetTester tester) async {
  await _tapText(tester, 'Jeda penawaran contoh');
  final confirm = find.widgetWithText(FilledButton, 'Jeda penawaran contoh');
  await _show(tester, confirm.last);
  await tester.tap(confirm.last);
  await tester.pumpAndSettle();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final target = find.text(text);
  await _show(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      150,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}
