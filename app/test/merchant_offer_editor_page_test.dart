import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_editor_page.dart';
import 'package:pangankita/i18n/i18n.dart';

void main() {
  testWidgets('Home opens the merchant Editor and can reopen its local draft', (
    tester,
  ) async {
    await tester.pumpWidget(const PanganKitaApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed<void>(AppRoutes.home)
        .ignore();
    await tester.pumpAndSettle();

    final link = find.text('Lihat pratinjau untuk toko');
    if (link.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        link,
        180,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();

    await _openFromSurplus(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Roti draf UI');
    await tester.tap(find.text('Simpan draf'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Draf tersimpan untuk sesi ini'),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Kelola surplus'), findsOneWidget);
    expect(find.text('Roti draf UI'), findsNothing);
    await _openFromSurplus(tester);
    expect(find.text('Roti draf UI'), findsOneWidget);
    expect(
      find.textContaining('Draf tersimpan untuk sesi ini'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('accepts a bundled preview photo without saving a draft', (
    tester,
  ) async {
    await _pumpEditor(tester);
    await tester.tap(find.text('Ubah foto'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Roti isi cokelat'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Roti isi cokelat'), findsOneWidget);

    expect(find.textContaining('Draf tersimpan untuk sesi ini'), findsNothing);
  });

  testWidgets('discount rejects decimals and inverted prices', (tester) async {
    await _pumpEditor(tester);
    expect(find.text('Hemat 50%'), findsOneWidget);
    final surplus = find.byType(TextFormField).at(2);
    await tester.ensureVisible(surplus);
    await tester.enterText(surplus, '12000');
    await tester.pumpAndSettle();
    expect(find.text('Hemat 60%'), findsOneWidget);

    await tester.enterText(surplus, '12,5');
    await tester.pumpAndSettle();
    expect(find.textContaining('Hemat'), findsNothing);
    await tester.tap(find.text('Tinjau penawaran'));
    await tester.pumpAndSettle();
    expect(
      find.text('Masukkan harga rupiah bulat di atas nol.'),
      findsOneWidget,
    );

    await tester.enterText(surplus, '40.000');
    await tester.tap(find.text('Tinjau penawaran'));
    await tester.pumpAndSettle();
    expect(
      find.text('Harga surplus harus di bawah harga awal.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'validates required inputs even after the field scrolls offscreen',
    (tester) async {
      await _pumpEditor(tester);
      final contents = find.byType(TextFormField).last;
      await tester.ensureVisible(contents);
      await tester.enterText(contents, '  ');
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, 400),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tinjau penawaran'));
      await tester.pumpAndSettle();
      expect(find.text('Wajib diisi.'), findsOneWidget);
      expect(find.byType(MerchantOfferEditorPage), findsOneWidget);
    },
  );

  testWidgets('category changes and the pack quantity cannot drop below one', (
    tester,
  ) async {
    await _pumpEditor(tester);
    final category = find.byType(DropdownButtonFormField<int>);
    await tester.ensureVisible(category);
    await tester.tap(category);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aneka nasi').last);
    await tester.pumpAndSettle();
    expect(find.text('Aneka nasi'), findsOneWidget);

    final minus = find.byWidgetPredicate(
      (widget) =>
          widget is IconButton && widget.tooltip == 'Kurangi satu paket',
    );
    await tester.ensureVisible(minus);
    await tester.tap(minus);
    await tester.pumpAndSettle();
    await tester.tap(minus);
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(minus).onPressed, isNull);
    await tester.tap(find.byTooltip('Tambah satu paket'));
    await tester.pumpAndSettle();
    expect(tester.widget<IconButton>(minus).onPressed, isNotNull);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('fits width $width with larger text and keyboard insets', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      await _pumpEditor(tester, scale: 1.6);
      final contents = find.byType(TextFormField).last;
      await tester.ensureVisible(contents);
      await tester.tap(contents);
      tester.view.viewInsets = const FakeViewPadding(bottom: 310);
      await tester.pumpAndSettle();
      expect(find.text('Tinjau penawaran'), findsNothing);
      await tester.ensureVisible(contents);
      await tester.enterText(contents, '2 roti');
      expect(find.text('2 roti'), findsOneWidget);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('Tinjau penawaran'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, title, save, reviewAction) in [
    (const Locale('en'), 'Add food', 'Save draft', 'Review this offer'),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '添加食品',
      '保存草稿',
      '查看此优惠',
    ),
  ]) {
    testWidgets('editor title and actions localize to $locale', (tester) async {
      await _pumpEditor(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      expect(find.text(save), findsOneWidget);
      expect(find.text(reviewAction), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Future<void> _openFromSurplus(WidgetTester tester) async {
  await tester.tap(find.text('Tambah makanan'));
  await tester.pumpAndSettle();
  expect(find.byType(MerchantOfferEditorPage), findsOneWidget);
}

Future<void> _pumpEditor(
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
      home: const MerchantOfferEditorPage(),
    ),
  );
  await tester.pumpAndSettle();
}
