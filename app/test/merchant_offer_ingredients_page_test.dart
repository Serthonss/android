import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_editor_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_ingredients_draft.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_ingredients_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_timing_draft.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_timing_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import 'helpers/font_test_utils.dart';

const _ingredients = 'Tulis bahan utama contoh';
const _next = 'Tinjau penawaran';
const _save = 'Simpan draf';
const _none = 'Tidak ada yang dicantumkan pada contoh';
const _confirmed = 'Saya sudah memeriksa isian contoh ini.';
const _entry = 'Lanjut ke waktu & penyimpanan';
const _timingNext = 'Lanjut ke bahan & alergen';
const _cross = 'Status contoh';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  testWidgets(
    'Step 3 opens from the real merchant flow and retains saved examples',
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
      await _tap(tester, find.text('Tambah makanan'));
      await _tap(tester, find.text(_entry));
      final timing = find.byType(MerchantOfferTimingPage);
      tester.widget<MerchantOfferTimingPage>(timing).draft!.value =
          _validTiming();
      await _back(tester);
      await _tap(tester, find.text(_entry));
      await _tap(tester, find.text(_timingNext));
      final page = find.byType(MerchantOfferIngredientsPage);
      expect(
        ModalRoute.of(tester.element(page))?.settings.name,
        AppRoutes.merchantOfferIngredientsPreview,
      );
      expect(find.text('Langkah 3 dari 3 · Bahan & alergen'), findsOneWidget);
      final main = find.widgetWithText(TextFormField, _ingredients);
      await _show(tester, main);
      await tester.enterText(main, 'Daftar bahan simulasi');
      await _tap(tester, find.widgetWithText(FilterChip, 'Gandum'));
      await _tap(tester, find.text(_save));
      final draft = tester.widget<MerchantOfferIngredientsPage>(page).draft;
      expect(draft?.value?.allergens, {MerchantOfferAllergen.wheat});
      await _back(tester);
      expect(timing, findsOneWidget);
      await _back(tester);
      expect(find.byType(MerchantOfferEditorPage), findsOneWidget);
      await _tap(tester, find.text(_entry));
      await _tap(tester, find.text(_timingNext));
      await _show(tester, find.text('Daftar bahan simulasi'));
      expect(
        find.text('Draf bahan tersimpan untuk sesi Editor ini.'),
        findsOneWidget,
      );
      expect(
        tester.widget<MerchantOfferIngredientsPage>(page).draft?.value,
        same(draft?.value),
      );
    },
  );

  testWidgets(
    'saving distinguishes unanswered, explicitly none, and selected',
    (tester) async {
      final draft = ValueNotifier<MerchantOfferIngredientsDraft?>(null);
      addTearDown(draft.dispose);
      await _pumpIngredients(tester, draft: draft);

      await _tap(tester, find.text(_save));
      expect(draft.value?.allergens, isNull);

      await _tap(tester, find.text(_none));
      await _tap(tester, find.text(_save));
      expect(draft.value?.allergens, isEmpty);

      final wheat = find.widgetWithText(FilterChip, 'Gandum');
      final none = find.widgetWithText(CheckboxListTile, _none);
      await _tap(tester, wheat);
      expect(tester.widget<CheckboxListTile>(none).value, isFalse);
      await _tap(tester, find.widgetWithText(FilterChip, 'Susu'));
      await _tap(tester, find.text(_save));
      expect(draft.value?.allergens, {
        MerchantOfferAllergen.wheat,
        MerchantOfferAllergen.milk,
      });

      await _tap(tester, wheat);
      await _tap(tester, find.widgetWithText(FilterChip, 'Susu'));
      await _tap(tester, find.text(_save));
      expect(draft.value?.allergens, isNull);
    },
  );

  testWidgets(
    'review validates examples, never publishes, and resets on edits',
    (tester) async {
      _viewport(tester, 390);
      await _pumpIngredients(tester);
      final button = find.widgetWithText(FilledButton, _next);
      await _tap(tester, button);
      expect(
        find.text('Isi bahan utama contoh terlebih dahulu.'),
        findsOneWidget,
      );

      final main = find.widgetWithText(TextFormField, _ingredients);
      await _show(tester, main);
      await tester.enterText(main, 'Contoh saja');
      await _tap(tester, button);
      expect(
        find.text(
          'Pilih alergen contoh atau nyatakan tidak ada yang dicantumkan.',
        ),
        findsOneWidget,
      );
      await _tap(tester, find.text(_none));
      await _tap(tester, button);
      expect(
        find.text('Centang bahwa kamu sudah memeriksa isian contoh.'),
        findsOneWidget,
      );

      final check = find.widgetWithText(CheckboxListTile, _confirmed);
      await _tap(tester, check);
      await _tap(tester, button);
      expect(
        find.text(
          'Tinjau penawaran belum tersambung. Penawaran tidak diterbitkan.',
        ),
        findsOneWidget,
      );
      expect(find.byType(MerchantOfferIngredientsPage), findsOneWidget);

      await _tap(tester, find.widgetWithText(FilterChip, 'Gandum'));
      await _show(tester, check);
      expect(tester.widget<CheckboxListTile>(check).value, isFalse);
    },
  );

  testWidgets(
    'cross-contact starts unanswered and explicit unknown is preserved',
    (tester) async {
      final draft = ValueNotifier<MerchantOfferIngredientsDraft?>(null);
      addTearDown(draft.dispose);
      _viewport(tester, 390);
      await _pumpIngredients(tester, draft: draft);
      await _tap(tester, find.text(_save));
      expect(draft.value?.crossContact, isNull);

      await _tap(
        tester,
        find.widgetWithText(
          DropdownButtonFormField<MerchantOfferCrossContact>,
          _cross,
        ),
      );
      await _tap(tester, find.text('Belum diketahui').last);
      await _tap(tester, find.text(_save));
      expect(draft.value?.crossContact, MerchantOfferCrossContact.unknown);
    },
  );

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets(
      'ingredients fit $width with 1.6× text and on-screen keyboard',
      (tester) async {
        _viewport(tester, width);
        addTearDown(tester.view.resetViewInsets);
        await _pumpIngredients(tester, scale: 1.6);
        final main = find.widgetWithText(TextFormField, _ingredients);
        await _tap(tester, main);
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pumpAndSettle();
        expect(find.text(_next), findsNothing);
        await _show(tester, main);
        await tester.enterText(main, 'Bahan simulasi');
        expect(find.text('Bahan simulasi'), findsOneWidget);
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        final none = find.widgetWithText(CheckboxListTile, _none);
        await _show(tester, none);
        expect(none.hitTestable(), findsOneWidget);
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(_none))
              .didExceedMaxLines,
          isFalse,
        );
        final checkbox = find.widgetWithText(CheckboxListTile, _confirmed);
        await _show(tester, checkbox);
        expect(checkbox.hitTestable(), findsOneWidget);
        expect(tester.getSize(checkbox).height, greaterThanOrEqualTo(48));
        expect(
          find.widgetWithText(FilledButton, _next).hitTestable(),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (locale, title, action) in [
    (const Locale('en'), 'Ingredients & Allergens', 'Review offer'),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '配料与过敏原',
      '查看优惠预览',
    ),
  ]) {
    testWidgets('the ingredients form localizes to $locale', (tester) async {
      await _pumpIngredients(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      expect(find.widgetWithText(FilledButton, action), findsOneWidget);
    });
  }
}

MerchantOfferTimingDraft _validTiming() => MerchantOfferTimingDraft(
  preparedDay: DateTime(2026, 12, 14),
  preparedTime: const TimeOfDay(hour: 14, minute: 0),
  limitDay: DateTime(2026, 12, 14),
  limitTime: const TimeOfDay(hour: 21, minute: 0),
  pickupStart: const TimeOfDay(hour: 18, minute: 0),
  pickupEnd: const TimeOfDay(hour: 20, minute: 0),
  storage: MerchantOfferStorageExample.chilled,
);

void _viewport(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pumpIngredients(
  WidgetTester tester, {
  ValueNotifier<MerchantOfferIngredientsDraft?>? draft,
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
    home: MerchantOfferIngredientsPage(draft: draft),
  ),
);

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _show(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      160,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}
