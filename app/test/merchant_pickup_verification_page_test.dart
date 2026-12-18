import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_pickup_verification_page.dart';
import 'package:pangankita/i18n/i18n.dart';

const _confirmLabel = 'Simulasikan penyerahan';

void main() {
  testWidgets(
    'merchant queue opens verification without touching real orders',
    (tester) async {
      await tester.pumpWidget(const PanganKitaApp());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .pushNamed<void>(AppRoutes.home)
          .ignore();
      await tester.pumpAndSettle();
      await _tap(tester, 'Lihat pratinjau untuk toko');
      await tester.tap(find.text('Pesanan').last);
      await tester.pumpAndSettle();
      await _tap(tester, 'Siap Diambil');
      await _openVerificationFromEmptyQueue(tester);
      expect(find.byType(MerchantPickupVerificationPage), findsOneWidget);
      final page = tester.element(find.byType(MerchantPickupVerificationPage));
      expect(
        ModalRoute.of(page)?.settings.name,
        AppRoutes.merchantPickupVerificationPreview,
      );

      await _check(tester, '000000');
      await _confirm(tester);
      expect(find.text('Simulasi pengambilan berhasil'), findsOneWidget);
      await _tap(tester, 'Lihat rincian');
      expect(find.text('Rincian pesanan contoh'), findsOneWidget);
      await _tap(tester, 'Tutup');
      await _tap(tester, 'Kembali ke antrean');
      expect(find.text('Pesanan toko'), findsOneWidget);
      expect(
        find.text('Belum ada pesanan siap diambil dalam contoh ini.'),
        findsOneWidget,
      );
      await _openVerificationFromEmptyQueue(tester);
      await _check(tester, '000000');
      expect(find.text('Verifikasi Pengambilan'), findsOneWidget);
    },
  );

  testWidgets('only the exact sample code matches and errors reset on input', (
    tester,
  ) async {
    await _pumpPreview(tester);
    await _check(tester, '12');
    expect(find.text('Masukkan 6 digit kode contoh.'), findsOneWidget);
    expect(find.text('Periksa lagi'), findsOneWidget);
    await _check(tester, '0000007');
    expect(find.text('Masukkan 6 digit kode contoh.'), findsOneWidget);
    await _check(tester, '483291');
    expect(
      find.text('Kode tidak ditemukan dalam contoh toko ini.'),
      findsOneWidget,
    );
    expect(find.text('Nadia (contoh)'), findsNothing);
    await _check(tester, '000000');
    expect(find.text('Kode cocok · Pesanan #DEMO-1042'), findsOneWidget);
    await _tap(tester, 'Ubah');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      isEmpty,
    );
  });

  testWidgets('handoff needs both checks and consumed code cannot be reused', (
    tester,
  ) async {
    await _pumpPreview(tester);
    await _check(tester, '000000');
    final confirm = find.widgetWithText(FilledButton, _confirmLabel);
    await _show(tester, confirm);
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await _tap(tester, 'Jumlah dan makanan contoh sudah sesuai.');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await _tap(tester, 'Pembayaran contoh sudah diterima.');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
    await _tap(tester, 'Jumlah dan makanan contoh sudah sesuai.');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await _tap(tester, 'Jumlah dan makanan contoh sudah sesuai.');
    await _tap(tester, _confirmLabel);
    await _tap(tester, 'Lihat rincian');
    await _tap(tester, 'Periksa kode lain');
    await _check(tester, '000000');
    expect(find.text('Pesanan contoh sudah diambil'), findsOneWidget);
    expect(find.text(_confirmLabel), findsNothing);
  });

  testWidgets(
    'QR fallback has no camera access and still allows manual entry',
    (tester) async {
      await _pumpPreview(tester);
      await _tap(tester, 'Pratinjau pindai QR');
      expect(find.text('Kamera tidak tersedia dalam demo'), findsOneWidget);
      expect(find.text('Buka pengaturan'), findsNothing);
      await _check(tester, '000000');
      expect(find.text('Verifikasi Pengambilan'), findsOneWidget);
    },
  );

  testWidgets('uncertain status cannot confirm or contact external support', (
    tester,
  ) async {
    await _pumpPreview(tester);
    await _check(tester, '000001');
    expect(find.text('Status belum terpastikan'), findsOneWidget);
    expect(find.text(_confirmLabel), findsNothing);
    await _tap(tester, 'Periksa status');
    expect(
      find.text('Pemeriksaan status tidak tersedia dalam demo offline.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _tap(tester, 'Bantuan toko');
    expect(
      find.text('Bantuan toko tidak terhubung dalam demo offline.'),
      findsOneWidget,
    );
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('fits $width with 1.6x text and keyboard insets', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      await _pumpPreview(tester, scale: 1.6);
      final field = find.byType(TextField);
      await _show(tester, field);
      expect(tester.getSize(field).height, greaterThanOrEqualTo(48));
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      await _show(tester, field);
      await tester.enterText(field, '000000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await _show(tester, find.text(_confirmLabel));
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, title, error) in [
    (const Locale('en'), 'Check pickup code', 'Enter a six-digit sample code.'),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '检查取餐码',
      '请输入六位示例码。',
    ),
  ]) {
    testWidgets('pickup form and errors are localized in $locale', (
      tester,
    ) async {
      await _pumpPreview(tester, locale: locale);
      expect(find.text(title), findsOneWidget);
      final check = find.byType(FilledButton);
      await _show(tester, check);
      await tester.tap(check);
      await tester.pumpAndSettle();
      expect(find.text(error), findsOneWidget);
    });
  }
}

Future<void> _pumpPreview(
  WidgetTester tester, {
  Locale locale = const Locale('id'),
  double scale = 1,
}) => tester.pumpWidget(
  MaterialApp(
    theme: PanganKitaTheme.light,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child ?? const SizedBox.shrink(),
    ),
    home: const MerchantPickupVerificationPage(),
  ),
);

Future<void> _openVerificationFromEmptyQueue(WidgetTester tester) async {
  final action = find.byTooltip('Cek kode');
  await _show(tester, action);
  await tester.tap(action);
  await tester.pumpAndSettle();
}

Future<void> _confirm(WidgetTester tester) async {
  await _tap(tester, 'Jumlah dan makanan contoh sudah sesuai.');
  await _tap(tester, 'Pembayaran contoh sudah diterima.');
  await _tap(tester, _confirmLabel);
}

Future<void> _check(WidgetTester tester, String input) async {
  final field = find.byType(TextField);
  final button = find.byType(FilledButton);
  await _show(tester, field);
  await tester.enterText(field, input);
  await _show(tester, button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  final target = find.text(text);
  await _show(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder target) async {
  final scrollable = find.byType(Scrollable).first;
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(target, 180, scrollable: scrollable);
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}
