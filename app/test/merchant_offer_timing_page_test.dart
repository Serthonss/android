import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_editor_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_ingredients_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_timing_draft.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_timing_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import 'helpers/font_test_utils.dart';

const _entry = 'Lanjut ke waktu & penyimpanan';
const _next = 'Lanjut ke bahan & alergen';
const _save = 'Simpan draf';
const _saved = 'Draf waktu tersimpan untuk sesi Editor ini.';
const _storeNote = 'Petunjuk toko (opsional)';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  test('the demo checks order and bounds without a real deadline', () {
    expect(
      const MerchantOfferTimingDraft().issue,
      MerchantOfferTimingIssue.incomplete,
    );
    expect(_example().issue, isNull);
    expect(
      _example(limit: const TimeOfDay(hour: 12, minute: 0)).issue,
      MerchantOfferTimingIssue.limitOrder,
    );
    expect(
      _example(end: const TimeOfDay(hour: 17, minute: 0)).issue,
      MerchantOfferTimingIssue.pickupOrder,
    );
    expect(
      _example(end: const TimeOfDay(hour: 22, minute: 0)).issue,
      MerchantOfferTimingIssue.pickupBounds,
    );
  });

  testWidgets('real Editor opens timing and keeps only session-local saves', (
    tester,
  ) async {
    _viewport(tester, 390);
    await tester.pumpWidget(const PanganKitaApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed<void>(AppRoutes.merchantSurplusPreview)
        .ignore();
    await tester.pumpAndSettle();

    await _tapText(tester, 'Tambah makanan');
    final title = find.byType(TextFormField).first;
    await _show(tester, title);
    await tester.enterText(title, 'Nama penawaran contoh');
    await _tapText(tester, _entry);
    final timing = find.byType(MerchantOfferTimingPage);
    expect(timing, findsOneWidget);
    expect(
      ModalRoute.of(tester.element(timing))?.settings.name,
      AppRoutes.merchantOfferTimingPreview,
    );
    expect(find.text(_saved), findsNothing);

    final note = find.byType(TextFormField).first;
    await _show(tester, note);
    await tester.enterText(note, 'Catatan simulasi sesi');
    await _tapText(tester, _save);
    expect(find.text(_saved), findsOneWidget);
    await _backFrom(tester, MerchantOfferTimingPage);
    expect(find.byType(MerchantOfferEditorPage), findsOneWidget);
    expect(find.text('Nama penawaran contoh'), findsOneWidget);
    await _tapText(tester, _entry);
    await _show(tester, find.text('Catatan simulasi sesi'));
    expect(find.text(_saved), findsOneWidget);
  });

  testWidgets('all example fields must be set before opening ingredients', (
    tester,
  ) async {
    await _pumpTiming(tester);
    await _tapText(tester, _next);
    expect(
      find.text('Lengkapi tanggal, waktu, dan pilihan penyimpanan contoh.'),
      findsOneWidget,
    );
    expect(find.textContaining('Penawaran tidak diterbitkan'), findsNothing);
  });

  testWidgets('valid timing hands off to the ingredients route', (
    tester,
  ) async {
    final data = ValueNotifier<MerchantOfferTimingDraft?>(_example());
    addTearDown(data.dispose);
    await _pumpTiming(tester, draft: data);
    await _tapText(tester, _next);
    expect(find.byType(MerchantOfferIngredientsPage), findsOneWidget);
    await _backFrom(tester, MerchantOfferIngredientsPage);
    expect(find.byType(MerchantOfferTimingPage), findsOneWidget);
    expect(find.text(_saved), findsOneWidget);
  });

  testWidgets('uses the calendar and clock dialogs for example inputs', (
    tester,
  ) async {
    await _pumpTiming(tester);
    final calendar = find.byTooltip('Tanggal dibuat');
    await _show(tester, calendar);
    await tester.tap(calendar);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    final clock = find.byTooltip('Jam dibuat');
    await _show(tester, clock);
    await tester.tap(clock);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('timing fits $width at 1.6× with keyboard insets', (
      tester,
    ) async {
      _viewport(tester, width);
      addTearDown(tester.view.resetViewInsets);
      await _pumpTiming(tester, scale: 1.6);
      final note = find.widgetWithText(TextFormField, _storeNote);
      await _show(tester, note);
      await tester.tap(note);
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      expect(find.text(_next), findsNothing);
      await _show(tester, note);
      await tester.enterText(note, 'Isian waktu contoh');
      expect(find.text('Isian waktu contoh'), findsOneWidget);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      final button = find.widgetWithText(FilledButton, _next);
      expect(button.hitTestable(), findsOneWidget);
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, title, action) in [
    (
      const Locale('en'),
      'Timing & storage',
      'Continue to ingredients & allergens',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '时间与储存',
      '继续填写食材与过敏原',
    ),
  ]) {
    testWidgets('localizes merchant timing in $locale', (tester) async {
      await _pumpTiming(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      expect(find.widgetWithText(FilledButton, action), findsOneWidget);
    });
  }
}

MerchantOfferTimingDraft _example({
  TimeOfDay limit = const TimeOfDay(hour: 21, minute: 0),
  TimeOfDay end = const TimeOfDay(hour: 20, minute: 0),
}) => MerchantOfferTimingDraft(
  preparedDay: DateTime(2026, 12, 14),
  preparedTime: const TimeOfDay(hour: 14, minute: 0),
  limitDay: DateTime(2026, 12, 14),
  limitTime: limit,
  pickupStart: const TimeOfDay(hour: 18, minute: 0),
  pickupEnd: end,
  storage: MerchantOfferStorageExample.chilled,
);

void _viewport(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pumpTiming(
  WidgetTester tester, {
  ValueNotifier<MerchantOfferTimingDraft?>? draft,
  Locale locale = const Locale('id'),
  double scale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: PanganKitaTheme.light,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    locale: locale,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child ?? const SizedBox.shrink(),
    ),
    routes: {
      AppRoutes.merchantOfferIngredientsPreview: (_) =>
          const MerchantOfferIngredientsPage(),
    },
    home: MerchantOfferTimingPage(draft: draft),
  ),
);

Future<void> _backFrom(WidgetTester tester, Type page) async {
  await tester.tap(
    find.descendant(of: find.byType(page), matching: find.byType(BackButton)),
  );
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
      180,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}
