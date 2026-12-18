import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_review_data.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_review_page.dart';
import 'package:pangankita/i18n/i18n.dart';

const MerchantOfferReviewData _sample = (
  name: 'Roti contoh untuk pratinjau',
  originalPrice: 30000,
  surplusPrice: 15000,
  packages: 3,
  alternatePhoto: false,
  savingsPercent: 50,
);

void main() {
  testWidgets(
    'real merchant flow reviews current inputs and keeps them on Back',
    (tester) async {
      await tester.pumpWidget(const PanganKitaApp());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed<void>(AppRoutes.home)
          .ignore();
      await tester.pumpAndSettle();
      await _show(tester, find.text('Lihat pratinjau untuk toko'));
      await tester.tap(find.text('Lihat pratinjau untuk toko'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah makanan'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.first, 'Draf roti milik toko');
      await tester.ensureVisible(fields.at(2));
      await tester.enterText(fields.at(2), '12.000');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final increment = find.byTooltip('Tambah satu paket');
      await _show(tester, increment);
      await tester.tap(increment);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tinjau penawaran'));
      await tester.pumpAndSettle();

      expect(find.byType(MerchantOfferReviewPage), findsOneWidget);
      expect(find.text('Draf roti milik toko'), findsOneWidget);
      expect(find.text('Rp30.000'), findsOneWidget);
      expect(find.text('Rp12.000'), findsOneWidget);
      expect(find.text('4 paket dalam draf'), findsOneWidget);
      expect(find.text('Hemat 60%'), findsOneWidget);

      await tester.tap(find.text('Kembali ke draf'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextFormField>(fields.first).controller?.text,
        'Draf roti milik toko',
      );
      expect(
        tester.widget<TextFormField>(fields.at(2)).controller?.text,
        '12.000',
      );
      expect(find.textContaining('Draf tersimpan'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'unentered details stay unknown and demo publishing does not submit',
    (tester) async {
      await _pumpReview(tester);
      final publish = find.widgetWithText(FilledButton, 'Terbitkan penawaran');
      expect(tester.widget<FilledButton>(publish).onPressed, isNull);
      expect(find.text('Draf · Belum terlihat oleh pembeli'), findsOneWidget);
      expect(find.text('Belum diisi dalam pratinjau.'), findsNWidgets(5));
      expect(find.textContaining('14 Des'), findsNothing);
      expect(find.textContaining('0–4'), findsNothing);
      final checkbox = find.byType(CheckboxListTile);
      await _show(tester, checkbox);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(publish).onPressed, isNotNull);
      await tester.tap(publish);
      await tester.pump();
      expect(
        find.text(
          'Penerbitan tidak tersedia dalam pratinjau. '
          'Tidak ada penawaran yang diterbitkan.',
        ),
        findsOneWidget,
      );
      expect(find.byType(MerchantOfferReviewPage), findsOneWidget);
      expect(find.textContaining('Penawaran berhasil'), findsNothing);
    },
  );

  testWidgets('unknown Review arguments show no actionable offer', (
    tester,
  ) async {
    await tester.pumpWidget(const PanganKitaApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed<void>(
          AppRoutes.merchantOfferReviewPreview,
          arguments: 'unexpected',
        )
        .ignore();
    await tester.pumpAndSettle();
    expect(
      find.text('Buka pratinjau ini dari Editor Penawaran.'),
      findsOneWidget,
    );
    expect(find.text('Terbitkan penawaran'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('review fits width $width with 1.6x text', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpReview(tester, scale: 1.6);
      final checkbox = find.byType(CheckboxListTile);
      await _show(tester, checkbox);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
      expect(find.text('Kembali ke draf'), findsOneWidget);
      expect(tester.widget<CheckboxListTile>(checkbox).value, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, title, publish, unavailable) in [
    (
      const Locale('en'),
      'Review offer',
      'Publish offer',
      'Draft · Not visible to customers',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '查看优惠',
      '发布优惠',
      '草稿 · 买家不可见',
    ),
  ]) {
    testWidgets('review labels localize to $locale', (tester) async {
      await _pumpReview(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      expect(find.text(publish), findsOneWidget);
      expect(find.text(unavailable), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _show(WidgetTester tester, Finder target) async {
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

Future<void> _pumpReview(
  WidgetTester tester, {
  Locale locale = const Locale('id'),
  double scale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: PanganKitaTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: const MerchantOfferReviewPage(offer: _sample),
    ),
  );
  await tester.pumpAndSettle();
}
