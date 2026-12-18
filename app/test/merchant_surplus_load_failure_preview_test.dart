import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import 'helpers/font_test_utils.dart';

const _menu = 'Opsi pratinjau toko';
const _entry = 'Simulasi gagal memuat';
const _title = 'Gagal memuat penawaran';
const _retry = 'Coba lagi';
const _draft = 'Buka draf tersimpan';
const _support = 'Hubungi kami (demo)';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  testWidgets('real merchant entry shows a simulation and retries locally', (
    tester,
  ) async {
    _setViewport(tester, 390);
    await _openMerchantFromHome(tester);

    expect(find.text('Croissant isi krim'), findsOneWidget);
    expect(find.text(_title), findsNothing);
    await _openFailure(tester);

    expect(find.text(_title), findsOneWidget);
    expect(find.text('Croissant isi krim'), findsNothing);
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.textContaining('tanpa menghubungi server'), findsOneWidget);
    final page = find.byType(SurplusPage);
    expect(
      ModalRoute.of(tester.element(page))?.settings.name,
      AppRoutes.merchantSurplusPreview,
    );

    await _tap(tester, find.widgetWithText(FilledButton, _retry));
    expect(find.text(_title), findsNothing);
    expect(find.text('Croissant isi krim'), findsOneWidget);
    expect(
      ModalRoute.of(tester.element(page))?.settings.name,
      AppRoutes.merchantSurplusPreview,
    );
    expect(find.text('Tambah makanan'), findsOneWidget);
  });

  testWidgets(
    'draft and support buttons never report fake data or leave Surplus',
    (tester) async {
      _setViewport(tester, 390);
      await _pump(tester);
      await _openFailure(tester);

      expect(find.text('Draf (1)'), findsNothing);
      expect(find.textContaining('Tidak ada draf'), findsNothing);
      await _tap(tester, find.widgetWithText(OutlinedButton, _draft));
      final absent = find.text(
        'Tidak ada draf yang tersimpan dalam sesi pratinjau ini.',
      );
      await _reveal(tester, absent);
      expect(absent, findsOneWidget);

      await _tap(tester, find.widgetWithText(TextButton, _support));
      final disconnected = find.text(
        'Kontak bantuan toko tidak tersambung dalam simulasi ini.',
      );
      await _reveal(tester, disconnected);
      expect(disconnected, findsOneWidget);
      expect(absent, findsNothing);
      expect(find.byType(SurplusPage), findsOneWidget);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, 490));
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(TextButton, 'Draf'));
      await _reveal(tester, absent);
      expect(absent, findsOneWidget);
      expect(find.text('Draf (1)'), findsNothing);
    },
  );

  testWidgets(
    'closed exits the simulated view and opens the normal closed tab',
    (tester) async {
      _setViewport(tester, 390);
      await _pump(tester);
      await _openFailure(tester);

      await _tap(tester, find.widgetWithText(TextButton, 'Ditutup'));
      expect(find.text(_title), findsNothing);
      final closed = find.text('Belum ada penawaran ditutup dalam contoh ini');
      await _reveal(tester, closed);
      expect(closed, findsOneWidget);
    },
  );

  testWidgets('system back first returns to the merchant list, then Home', (
    tester,
  ) async {
    _setViewport(tester, 390);
    await _openMerchantFromHome(tester);
    await _openFailure(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);
    expect(find.byType(SurplusPage), findsOneWidget);
    expect(find.text('Croissant isi krim'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SurplusPage), findsNothing);
    expect(find.text('Lihat pratinjau untuk toko'), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('failure actions fit $width with 1.6× text', (tester) async {
      _setViewport(tester, width);
      await _pump(tester, scale: 1.6);
      await _openFailure(tester);

      final heading = tester.renderObject<RenderParagraph>(
        find.text('Kelola surplus'),
      );
      expect(heading.didExceedMaxLines, isFalse);

      final draft = find.widgetWithText(OutlinedButton, _draft);
      await _reveal(tester, draft);
      expect(draft.hitTestable(), findsOneWidget);
      expect(tester.getSize(draft).height, greaterThanOrEqualTo(48));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(_draft))
            .didExceedMaxLines,
        isFalse,
      );

      await _tap(tester, draft);
      final feedback = find.textContaining('Tidak ada draf yang tersimpan');
      await _reveal(tester, feedback);
      expect(feedback.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, menu, entry, title, retry) in [
    (
      const Locale('en'),
      'Merchant preview options',
      'Simulate loading failure',
      'Couldn’t load offers',
      'Retry',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '商家预览选项',
      '模拟加载失败',
      '优惠加载失败',
      '重试',
    ),
  ]) {
    testWidgets('the simulated failure localizes to $locale', (tester) async {
      await _pump(tester, locale: locale);
      await _tap(tester, find.byTooltip(menu));
      await _tap(tester, find.text(entry));

      expect(find.text(title), findsOneWidget);
      expect(
        find.text(locale.languageCode == 'en' ? 'Offers' : '余量'),
        findsOneWidget,
      );
      await _reveal(tester, find.text(retry));
      expect(find.widgetWithText(FilledButton, retry), findsOneWidget);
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

Future<void> _openFailure(WidgetTester tester) async {
  await _tap(tester, find.byTooltip(_menu));
  await _tap(tester, find.text(_entry));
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
