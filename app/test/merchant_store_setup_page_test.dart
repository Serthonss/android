import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_store_setup_draft.dart';
import 'package:pangankita/features/merchant_preview/merchant_store_setup_page.dart';
import 'package:pangankita/i18n/i18n.dart';

void main() {
  testWidgets(
    'merchant Toko opens setup and retains saved values for its session',
    (tester) async {
      await tester.pumpWidget(const PanganKitaApp());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed<void>(AppRoutes.home)
          .ignore();
      await tester.pumpAndSettle();
      await _openSurplus(tester);
      await tester.tap(find.text('Toko'));
      await tester.pumpAndSettle();

      expect(find.byType(MerchantStoreSetupPage), findsOneWidget);
      expect(find.text('Langkah 2 dari 3 selesai'), findsOneWidget);
      final note = find.byType(TextField);
      await _show(tester, note);
      await tester.enterText(note, 'Ambil contoh di meja depan.');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final continueButton = find.text('Simpan dan lanjutkan');
      await _show(tester, continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();
      expect(find.text('Kelola surplus'), findsOneWidget);

      await tester.tap(find.byTooltip('Toko contoh'));
      await tester.pumpAndSettle();
      expect(find.text('Langkah 3 dari 3 selesai'), findsOneWidget);
      expect(
        tester.widget<TextField>(note).controller?.text,
        'Ambil contoh di meja depan.',
      );

      await _leaveSetup(tester);
      await tester.tap(find.byTooltip('Kembali ke Home pembeli'));
      await tester.pumpAndSettle();
      await _openSurplus(tester);
      await tester.tap(find.text('Toko'));
      await tester.pumpAndSettle();
      expect(find.text('Langkah 2 dari 3 selesai'), findsOneWidget);
      expect(find.text('Ambil contoh di meja depan.'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  for (final arguments in <Object?>[null, 'not a setup draft']) {
    testWidgets('direct setup without a valid draft cannot save ($arguments)', (
      tester,
    ) async {
      await tester.pumpWidget(const PanganKitaApp());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed<void>(
            AppRoutes.merchantStoreSetupPreview,
            arguments: arguments,
          )
          .ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      const unavailable =
          'Buka persiapan dari pratinjau toko untuk menyimpan contoh.';
      expect(find.text(unavailable), findsOneWidget);
      expect(find.text('Langkah 3 dari 3 selesai'), findsNothing);

      final setup = find.byType(MerchantStoreSetupPage);
      ScaffoldMessenger.of(tester.element(setup)).removeCurrentSnackBar();
      await tester.pumpAndSettle();
      final next = find.text('Simpan dan lanjutkan');
      await _show(tester, next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(setup, findsOneWidget);
      expect(find.text(unavailable), findsOneWidget);
      expect(find.text('Langkah 3 dari 3 selesai'), findsNothing);
    });
  }

  testWidgets(
    'pickup time is editable and only a valid same-day interval saves',
    (tester) async {
      final draft = ValueNotifier<MerchantStoreSetupDraft?>(null);
      addTearDown(draft.dispose);
      await _pumpSetup(tester, draft: draft);
      await _chooseStart(tester, previous: '18.00', hour: '21');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.textContaining('pada hari yang sama'), findsWidgets);
      expect(draft.value, isNull);

      await _chooseStart(tester, previous: '21.00', hour: '20');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(draft.value, isNull);

      await _chooseStart(tester, previous: '20.00', hour: '19');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(draft.value?.start, const TimeOfDay(hour: 19, minute: 0));
      expect(draft.value?.end, const TimeOfDay(hour: 20, minute: 0));
      expect(find.text('Langkah 3 dari 3 selesai'), findsOneWidget);
    },
  );

  testWidgets(
    'sample identity stays non-editable; Later does not save changes',
    (tester) async {
      final draft = ValueNotifier<MerchantStoreSetupDraft?>(null);
      addTearDown(draft.dispose);
      await _pumpSetup(tester, draft: draft);
      final edits = tester.widgetList<TextButton>(
        find.widgetWithText(TextButton, 'Ubah'),
      );
      expect(edits, hasLength(2));
      expect(edits.every((button) => button.onPressed == null), isTrue);
      expect(find.textContaining('Jl.'), findsNothing);
      final note = find.byType(TextField);
      await _show(tester, note);
      await tester.enterText(note, 'Jangan simpan catatan uji ini.');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final later = find.text('Lanjut nanti');
      await _show(tester, later);
      await tester.tap(later);
      await tester.pumpAndSettle();
      expect(draft.value, isNull);
    },
  );

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('setup fits width $width, 1.6x text and keyboard insets', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      await _pumpSetup(tester, scale: 1.6);
      final note = find.byType(TextField);
      await _show(tester, note);
      await tester.tap(note);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await _show(tester, note);
      await tester.enterText(note, 'Catatan contoh');
      expect(find.text('Catatan contoh'), findsOneWidget);
      tester.view.resetViewInsets();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await _show(tester, find.text('Simpan dan lanjutkan'));
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, title, progress, action) in [
    (
      const Locale('en'),
      'Set up shop',
      '2 of 3 steps complete',
      'Save and continue',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '设置店铺',
      '已完成 3 个步骤中的 2 个',
      '保存并继续',
    ),
  ]) {
    testWidgets('setup localizes required controls to $locale', (tester) async {
      await _pumpSetup(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      expect(find.text(progress), findsOneWidget);
      await _show(tester, find.text(action));
      expect(find.text(action), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _chooseStart(
  WidgetTester tester, {
  required String previous,
  required String hour,
}) async {
  // The second time control may display the same time after a failed save.
  final button = find.widgetWithText(OutlinedButton, previous).first;
  await _show(tester, button);
  await tester.tap(button);
  await tester.pumpAndSettle();
  final dialog = find.byType(TimePickerDialog);
  final fields = find.descendant(of: dialog, matching: find.byType(TextField));
  expect(fields, findsNWidgets(2));
  await tester.enterText(fields.first, hour);
  await tester.enterText(fields.last, '00');
  final ok = MaterialLocalizations.of(tester.element(dialog)).okButtonLabel;
  await tester.tap(find.widgetWithText(TextButton, ok));
  await tester.pumpAndSettle();
}

Future<void> _openSurplus(WidgetTester tester) async {
  final entry = find.text('Lihat pratinjau untuk toko');
  await _show(tester, entry);
  await tester.tap(entry);
  await tester.pumpAndSettle();
}

Future<void> _leaveSetup(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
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

Future<void> _pumpSetup(
  WidgetTester tester, {
  Locale locale = const Locale('id'),
  double scale = 1,
  ValueNotifier<MerchantStoreSetupDraft?>? draft,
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
      home: MerchantStoreSetupPage(draft: draft),
    ),
  );
  await tester.pumpAndSettle();
}
