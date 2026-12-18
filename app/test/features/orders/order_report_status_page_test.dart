import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/orders/order_detail_page.dart';
import 'package:pangankita/features/orders/order_help_sheet.dart';
import 'package:pangankita/features/orders/order_report_status_page.dart';
import 'package:pangankita/i18n/i18n.dart';

import '../../helpers/font_test_utils.dart';

const _previewEntry = 'Lihat contoh status laporan';
const _reportStatus = 'Status laporan';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadBrandFonts);

  testWidgets('real customer order help opens a separate status example', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const PanganKitaApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed<void>(AppRoutes.home)
        .ignore();
    await tester.pumpAndSettle();

    await _tap(tester, 'Pesanan');
    final detail = find.text('Detail Pesanan');
    if (detail.evaluate().isEmpty) {
      await tester.scrollUntilVisible(detail, 150);
    }
    await tester.ensureVisible(detail.first);
    await tester.tap(detail.first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Buka Bantuan Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text(_previewEntry), findsNothing);
    await _tap(tester, 'Pesanan tidak sesuai');
    expect(
      find.text('Pelaporan masalah pesanan belum tersedia dalam demo offline.'),
      findsOneWidget,
    );
    await _tap(tester, _previewEntry);

    final report = find.byType(OrderReportStatusPage);
    expect(report, findsOneWidget);
    expect(
      ModalRoute.of(tester.element(report))?.settings.name,
      AppRoutes.orderReportStatusPreview,
    );
    expect(find.text(_reportStatus), findsOneWidget);
    expect(find.text('#LP-DEMO-0241 · Pesanan #PK-DEMO-1042'), findsOneWidget);
    expect(find.textContaining('Mawar'), findsNothing);
    await tester.tap(
      find.descendant(of: report, matching: find.byType(BackButton)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(OrderHelpSheet), findsOneWidget);
    expect(find.text('Hubungi Customer Service'), findsOneWidget);
  });

  testWidgets(
    'the timeline and example refund never claim a financial result',
    (tester) async {
      await _pumpPreview(tester);
      final events = [
        'Laporan diterima',
        'Bukti sedang diperiksa',
        'Keputusan laporan',
      ].map((event) => tester.getTopLeft(find.text(event)).dy).toList();
      expect(events, orderedEquals([...events]..sort()));
      expect(
        find.text('Pratinjau offline · bukan laporan nyata'),
        findsOneWidget,
      );
      expect(find.text('Belum diputuskan'), findsOneWidget);
      expect(find.textContaining('dana diterima'), findsNothing);
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets(
    'opens a built-in attachment illustration, then returns to the same status',
    (tester) async {
      await _pumpPreview(tester);
      await _tap(tester, 'Lihat');
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Lampiran contoh'), findsOneWidget);
      expect(
        find.textContaining('Tidak ada foto yang diunggah'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.bakery_dining_outlined), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      await _tap(tester, 'Tutup');
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Sedang ditinjau'), findsOneWidget);
    },
  );

  testWidgets('adding information or seeking help never sends anything', (
    tester,
  ) async {
    await _pumpPreview(tester);
    await _tap(tester, 'Tambahkan informasi');
    expect(
      find.text(
        'Informasi dan foto tidak dapat dikirim dalam pratinjau offline.',
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _tap(tester, 'Hubungi bantuan');
    expect(
      find.text('Bantuan langsung tidak terhubung dalam pratinjau offline.'),
      findsOneWidget,
    );
    expect(find.byType(TextField), findsNothing);
  });

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('report fits width $width and 1.6x text', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 700);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpPreview(tester, scale: 1.6);
      expect(find.text(_reportStatus), findsOneWidget);
      await _tap(tester, 'Lihat');
      expect(tester.takeException(), isNull);
      await _tap(tester, 'Tutup');
      final bottomAction = find.text('Hubungi bantuan');
      await _show(tester, bottomAction);
      expect(bottomAction.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, heading, review, pending) in [
    (const Locale('en'), 'Report status', 'Under review', 'Decision pending'),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '报告状态',
      '审核中',
      '尚未作出决定',
    ),
  ]) {
    testWidgets('report headings and decision localized in $locale', (
      tester,
    ) async {
      await _pumpPreview(tester, locale: locale);
      expect(find.text(heading), findsOneWidget);
      expect(find.text(review), findsOneWidget);
      expect(find.text(pending), findsOneWidget);
    });
  }

  testWidgets('the actual customer route previews both reference states', (
    tester,
  ) async {
    await _openFromActualOrder(tester);
    final detail = find.byType(OrderDetailPage, skipOffstage: false);
    expect(detail, findsOneWidget);
    final originalOrder = ModalRoute.of(tester.element(detail));

    await _selectStatus(tester, 'Perlu informasi tambahan');
    expect(find.text('Foto kemasan diperlukan'), findsOneWidget);
    expect(find.text('Belum diputuskan'), findsOneWidget);
    expect(find.text('Pengembalian dana diterima'), findsNothing);

    await _selectStatus(tester, 'Laporan selesai');
    expect(find.text('Laporan selesai · contoh'), findsOneWidget);
    expect(find.text('Pengembalian dana diterima'), findsOneWidget);
    expect(find.text('Rp30.000 · contoh'), findsOneWidget);
    await _show(
      tester,
      find.text('Ini hanya contoh. Tidak ada dana yang dikembalikan.'),
    );
    expect(find.text('Foto kemasan diperlukan'), findsNothing);
    await _tap(tester, 'Masih ada masalah?');
    expect(
      find.text('Bantuan langsung tidak terhubung dalam pratinjau offline.'),
      findsOneWidget,
    );
    await _tap(tester, 'Kembali ke pesanan');

    expect(find.byType(OrderReportStatusPage), findsNothing);
    expect(find.byType(OrderHelpSheet), findsNothing);
    expect(
      ModalRoute.of(tester.element(find.byType(OrderDetailPage))),
      same(originalOrder),
    );
  });

  testWidgets(
    'extra information and reply actions cannot collect or send data',
    (tester) async {
      await _pumpPreview(tester);
      await _selectStatus(tester, 'Perlu informasi tambahan');
      const message =
          'Informasi dan foto tidak dapat dikirim dalam pratinjau offline.';
      for (final action in ['Tambahkan informasi', 'Balas tanpa foto']) {
        await _tap(tester, action);
        expect(find.text(message), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(Image), findsNothing);
        expect(find.byType(AlertDialog), findsNothing);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }
      expect(find.text('Foto kemasan diperlukan'), findsOneWidget);
      await _selectStatus(tester, 'Sedang ditinjau');
      expect(find.text('Bukti sedang diperiksa'), findsOneWidget);
      expect(find.text('Foto kemasan diperlukan'), findsNothing);
    },
  );

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('report preview states fit $width and 1.6x text', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 680);
      tester.view.viewInsets = const FakeViewPadding(bottom: 140);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      await _pumpPreview(tester, scale: 1.6);
      await _selectStatus(tester, 'Perlu informasi tambahan');
      final reply = find.text('Balas tanpa foto');
      await _show(tester, reply);
      expect(reply.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);

      await _selectStatus(tester, 'Laporan selesai');
      expect(find.text('Pengembalian dana diterima'), findsOneWidget);
      final returnAction = find.text('Kembali ke pesanan');
      await _show(tester, returnAction);
      expect(returnAction.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, menu, request, photo, closed, noRefund) in [
    (
      const Locale('en'),
      'Report status preview options',
      'More information needed',
      'Packaging photo requested',
      'Report closed',
      'This is only an example. No money was refunded.',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '报告状态预览选项',
      '需要补充信息',
      '需要包装照片',
      '报告已结束',
      '这只是示例，没有发生任何退款。',
    ),
  ]) {
    testWidgets('both example variants are localized in $locale', (
      tester,
    ) async {
      await _pumpPreview(tester, locale: locale);
      await _selectStatus(tester, request, menu: menu);
      expect(find.text(photo), findsOneWidget);
      await _selectStatus(tester, closed, menu: menu);
      final disclaimer = find.text(noRefund);
      await _show(tester, disclaimer);
      expect(disclaimer, findsOneWidget);
      expect(tester.takeException(), isNull);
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
    home: const OrderReportStatusPage(),
  ),
);

Future<void> _tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  await _show(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _show(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      145,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

Future<void> _openFromActualOrder(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(const PanganKitaApp());
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .pushNamed<void>(AppRoutes.home)
      .ignore();
  await tester.pumpAndSettle();
  await _tap(tester, 'Pesanan');
  final detail = find.text('Detail Pesanan').first;
  await _show(tester, detail);
  await tester.tap(detail);
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Buka Bantuan Pesanan'));
  await tester.pumpAndSettle();
  await _tap(tester, 'Pesanan tidak sesuai');
  await _tap(tester, _previewEntry);
}

Future<void> _selectStatus(
  WidgetTester tester,
  String status, {
  String menu = 'Opsi pratinjau status laporan',
}) async {
  final options = find.byTooltip(menu);
  if (options.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      options,
      -145,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await _show(tester, options);
  await tester.tap(options);
  await tester.pumpAndSettle();
  final choice = find.descendant(
    of: find.byWidgetPredicate((widget) => widget is PopupMenuItem<Object?>),
    matching: find.text(status),
  );
  await tester.tap(choice);
  await tester.pumpAndSettle();
}
