import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_copy_draft.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_copy_draft_page.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import 'helpers/font_test_utils.dart';

const _copyEntry = 'Tawarkan lagi';
const _quantity = 'Jumlah paket contoh';
const _save = 'Simpan Draf Terlebih Dahulu';
const _publish = 'Terbitkan Penawaran';
const _banner = 'Berhasil disalin ke draf contoh';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  test(
    'quantity and WIB sample chronology are checked without eligibility',
    () {
      expect(
        const MerchantOfferCopyDraft().issue,
        MerchantCopyIssue.incomplete,
      );
      expect(_filled(quantity: '0').issue, MerchantCopyIssue.incomplete);
      expect(_filled(quantity: '1.5').issue, MerchantCopyIssue.incomplete);
      expect(
        _filled(limit: const TimeOfDay(hour: 13, minute: 0)).issue,
        MerchantCopyIssue.limit,
      );
      expect(
        _filled(end: const TimeOfDay(hour: 17, minute: 0)).issue,
        MerchantCopyIssue.pickupOrder,
      );
      expect(
        _filled(end: const TimeOfDay(hour: 22, minute: 0)).issue,
        MerchantCopyIssue.pickupBounds,
      );
      expect(_filled().issue, isNull);
    },
  );

  testWidgets(
    'the real closed sample copies display fields, not stock or schedules',
    (tester) async {
      _viewport(tester, 390);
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
      await _tap(tester, find.text('Ditutup'));
      await _tap(tester, find.text(_copyEntry));
      final page = find.byType(MerchantOfferCopyDraftPage);
      expect(
        ModalRoute.of(tester.element(page))?.settings.name,
        AppRoutes.merchantOfferCopyDraftPreview,
      );
      expect(find.text(_banner), findsOneWidget);
      expect(find.text('Croissant isi krim'), findsOneWidget);
      expect(find.text('Rp30.000'), findsOneWidget);
      expect(find.text('Rp15.000'), findsOneWidget);
      expect(
        find.descendant(of: page, matching: find.byType(Image)),
        findsNothing,
      );
      expect(find.byIcon(Icons.bakery_dining_outlined), findsOneWidget);
      expect(find.textContaining('3 tersedia'), findsNothing);

      final quantity = find.widgetWithText(TextFormField, _quantity);
      await _show(tester, quantity);
      expect(tester.widget<TextFormField>(quantity).controller?.text, isEmpty);
      final date = find.byTooltip('Tanggal dibuat');
      await _show(tester, date);
      expect(
        find.descendant(of: date, matching: find.text('Pilih tanggal')),
        findsOneWidget,
      );
      final pickup = find.byTooltip('Jam mulai pengambilan');
      await _show(tester, pickup);
      expect(
        find.descendant(of: pickup, matching: find.text('Mulai · Pilih jam')),
        findsOneWidget,
      );

      await _show(tester, quantity);
      await tester.enterText(quantity, '9');
      await _tap(tester, find.widgetWithText(OutlinedButton, _save));
      expect(find.textContaining('Draf contoh tersimpan'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await _tap(tester, find.text(_copyEntry));
      await _show(tester, quantity);
      expect(tester.widget<TextFormField>(quantity).controller?.text, '9');

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Kembali ke Home pembeli'));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Lihat pratinjau untuk toko'));
      await _tap(tester, find.text('Ditutup'));
      await _tap(tester, find.text(_copyEntry));
      await _show(tester, quantity);
      expect(tester.widget<TextFormField>(quantity).controller?.text, isEmpty);
    },
  );

  testWidgets(
    'new dates and clocks use native pickers; no automatic selection',
    (tester) async {
      _viewport(tester, 390);
      await _pump(tester);
      final day = find.byTooltip('Tanggal dibuat');
      await _tap(tester, day);
      expect(find.byType(DatePickerDialog), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: day, matching: find.text('Pilih tanggal')),
        findsOneWidget,
      );

      await _tap(tester, find.byTooltip('Jam dibuat'));
      expect(find.byType(TimePickerDialog), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      final clock = find.byTooltip('Jam dibuat');
      expect(
        find.descendant(of: clock, matching: find.text('Pilih jam')),
        findsOneWidget,
      );
    },
  );

  testWidgets('dismissible sample banner and publish check never publish', (
    tester,
  ) async {
    final session = ValueNotifier<MerchantOfferCopyDraft?>(_filled());
    addTearDown(session.dispose);
    _viewport(tester, 390);
    await _pump(tester, session: session);

    final closeLabel = MaterialLocalizations.of(
      tester.element(find.byType(MerchantOfferCopyDraftPage)),
    ).closeButtonTooltip;
    await _tap(tester, find.byTooltip(closeLabel));
    expect(find.text(_banner), findsNothing);

    final publish = find.widgetWithText(FilledButton, _publish);
    await _tap(tester, publish);
    final message = find.text(
      'Penawaran tidak diterbitkan. Tombol ini hanya pratinjau.',
    );
    await _show(tester, message);
    expect(message, findsOneWidget);
    expect(find.byType(MerchantOfferCopyDraftPage), findsOneWidget);
    expect(session.value?.quantity, '3');
  });

  testWidgets(
    'empty batch receives local feedback and does not save on publish',
    (tester) async {
      final session = ValueNotifier<MerchantOfferCopyDraft?>(null);
      addTearDown(session.dispose);
      _viewport(tester, 390);
      await _pump(tester, session: session);
      await _tap(tester, find.widgetWithText(FilledButton, _publish));
      final message = find.text(
        'Isi jumlah paket positif serta tanggal dan jam batch contoh.',
      );
      await _show(tester, message);
      expect(message, findsOneWidget);
      expect(session.value, isNull);
    },
  );

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('copy draft fits $width at 1.6× with keyboard insets', (
      tester,
    ) async {
      _viewport(tester, width);
      final session = ValueNotifier<MerchantOfferCopyDraft?>(null);
      addTearDown(session.dispose);
      addTearDown(tester.view.resetViewInsets);
      await _pump(tester, session: session, scale: 1.6);
      final quantity = find.widgetWithText(TextFormField, _quantity);
      await _tap(tester, quantity);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await _show(tester, quantity);
      await tester.enterText(quantity, '7');
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      final button = find.widgetWithText(OutlinedButton, _save);
      await _show(tester, button);
      expect(button.hitTestable(), findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      expect(
        tester
            .renderObject<RenderParagraph>(find.text(_save))
            .didExceedMaxLines,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, title, buttonText) in [
    (const Locale('en'), 'Copied Draft', 'Save Draft First'),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '复制草稿',
      '先保存草稿',
    ),
  ]) {
    testWidgets('copy draft localizes to $locale', (tester) async {
      await _pump(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      await _show(tester, find.text(buttonText));
      expect(find.widgetWithText(OutlinedButton, buttonText), findsOneWidget);
    });
  }
}

MerchantOfferCopyDraft _filled({
  String quantity = '3',
  TimeOfDay limit = const TimeOfDay(hour: 21, minute: 0),
  TimeOfDay end = const TimeOfDay(hour: 20, minute: 0),
}) => MerchantOfferCopyDraft(
  quantity: quantity,
  days: {
    MerchantCopyDay.prepared: DateTime(2026, 12, 14),
    MerchantCopyDay.limit: DateTime(2026, 12, 14),
  },
  clocks: {
    MerchantCopyClock.prepared: const TimeOfDay(hour: 14, minute: 0),
    MerchantCopyClock.limit: limit,
    MerchantCopyClock.pickupStart: const TimeOfDay(hour: 18, minute: 0),
    MerchantCopyClock.pickupEnd: end,
  },
);

void _viewport(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 840);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pump(
  WidgetTester tester, {
  ValueNotifier<MerchantOfferCopyDraft?>? session,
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
    home: MerchantOfferCopyDraftPage(session: session),
  ),
);

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _show(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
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
