import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_app.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_orders_page.dart';
import 'package:pangankita/features/merchant_preview/merchant_pickup_verification_page.dart';
import 'package:pangankita/features/merchant_preview/surplus_page.dart';
import 'package:pangankita/i18n/i18n.dart';

const _readyTab = 'Siap Diambil';
const _emptyTitle = 'Antrean siap diambil kosong';
const _completedAction = 'Lihat pesanan selesai';
const _offersAction = 'Kelola penawaran';

void main() {
  testWidgets('order alert replaces Surplus and back returns to Home', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.merchantSurplusPreview,
                ),
                child: const Text('Buka toko'),
              ),
            ),
          ),
        ),
        routes: {
          AppRoutes.merchantSurplusPreview: (context) => const SurplusPage(),
          AppRoutes.merchantOrdersPreview: (context) =>
              const MerchantOrdersPage(),
        },
      ),
    );
    await tester.tap(find.text('Buka toko'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lihat'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan toko'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Buka toko'), findsOneWidget);
  });

  testWidgets('Surplus navigation opens merchant order preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PanganKitaTheme.light,
        home: const SurplusPage(),
        routes: {
          AppRoutes.merchantSurplusPreview: (context) => const SurplusPage(),
          AppRoutes.merchantOrdersPreview: (context) =>
              const MerchantOrdersPage(),
        },
      ),
    );
    await tester.tap(find.text('Pesanan').last);
    await tester.pumpAndSettle();
    expect(find.text('Pesanan toko'), findsOneWidget);
    expect(find.text('2 × Croissant isi krim'), findsOneWidget);
    expect(
      find.text('Pratinjau toko · semua pesanan adalah contoh'),
      findsOneWidget,
    );

    await tester.tap(find.text('Siap Diambil'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada pesanan siap diambil dalam contoh ini.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(
      find.text('Belum ada pesanan selesai dalam contoh ini.'),
      findsOneWidget,
    );
  });

  testWidgets('ready action does not change example order state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: PanganKitaTheme.light,
        home: const MerchantOrdersPage(),
      ),
    );
    await tester.tap(find.text('Tandai siap diambil').first);
    await tester.pump();
    expect(
      find.text('Status pesanan tidak dapat diubah dalam pratinjau offline.'),
      findsOneWidget,
    );
    expect(find.text('2 × Croissant isi krim'), findsOneWidget);
  });

  for (final width in [320.0, 390.0]) {
    testWidgets('merchant orders fit $width with larger text', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: PanganKitaTheme.light,
          home: const MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(1.6)),
            child: MerchantOrdersPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
    'actual merchant route opens the empty queue and its destinations',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 850);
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
      await _tapQueueTarget(tester, find.text('Lihat pratinjau untuk toko'));
      await _tapQueueTarget(
        tester,
        find.widgetWithText(NavigationDestination, 'Pesanan'),
      );

      final orders = find.byType(MerchantOrdersPage);
      final initialRoute = ModalRoute.of(tester.element(orders));
      expect(initialRoute?.settings.name, AppRoutes.merchantOrdersPreview);
      await _tapQueueTarget(tester, find.text(_readyTab));
      expect(find.text(_emptyTitle), findsOneWidget);
      expect(find.text('Tidak ada catatan pengambilan demo.'), findsOneWidget);
      expect(find.textContaining('12 paket'), findsNothing);
      expect(find.byType(Image), findsNothing);
      expect(find.text('Tandai siap diambil'), findsNothing);
      expect(_selectedTab(_readyTab), findsOneWidget);

      await _tapQueueTarget(tester, find.byTooltip('Cek kode'));
      expect(find.byType(MerchantPickupVerificationPage), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(_emptyTitle), findsOneWidget);

      await _tapQueueTarget(tester, find.text(_completedAction));
      expect(ModalRoute.of(tester.element(orders)), same(initialRoute));
      expect(_selectedTab('Selesai'), findsOneWidget);
      expect(
        find.text('Belum ada pesanan selesai dalam contoh ini.'),
        findsOneWidget,
      );
      expect(find.text(_emptyTitle), findsNothing);

      await _tapQueueTarget(tester, find.text(_readyTab));
      await _tapQueueTarget(tester, find.text(_offersAction));
      final surplus = find.byType(SurplusPage);
      expect(surplus, findsOneWidget);
      expect(
        ModalRoute.of(tester.element(surplus))?.settings.name,
        AppRoutes.merchantSurplusPreview,
      );
      expect(orders, findsNothing);
    },
  );

  for (final width in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('empty pickup controls fit $width at 1.6x', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpQueue(tester, scale: 1.6);
      final ready = find.text(_readyTab);
      await _showQueueTarget(tester, ready);
      expect(
        find.ancestor(of: ready, matching: find.byType(Wrap)),
        findsOneWidget,
      );
      await _tapQueueTarget(tester, ready);
      final completed = find.widgetWithText(OutlinedButton, _completedAction);
      await _showQueueTarget(tester, completed);
      expect(completed.hitTestable(), findsOneWidget);
      expect(tester.getSize(completed).height, greaterThanOrEqualTo(48));
      final offers = find.widgetWithText(TextButton, _offersAction);
      await _showQueueTarget(tester, offers);
      expect(offers.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (locale, tab, title, completed, offers, surplus) in [
    (
      const Locale('en'),
      'Ready for pickup',
      'No orders ready for pickup',
      'View completed orders',
      'Manage offers',
      'Surplus food',
    ),
    (
      const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
      '待取餐',
      '取餐队列为空',
      '查看已完成订单',
      '管理优惠',
      '剩余食品',
    ),
  ]) {
    testWidgets('empty queue and navigation are localized in $locale', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 680);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _pumpQueue(tester, locale: locale, scale: 1.6);
      await _tapQueueTarget(tester, find.text(tab));
      await _showQueueTarget(tester, find.text(title));
      expect(find.text(title).hitTestable(), findsOneWidget);
      expect(
        find.widgetWithText(NavigationDestination, surplus),
        findsOneWidget,
      );
      await _showQueueTarget(tester, find.text(completed));
      expect(find.text(completed).hitTestable(), findsOneWidget);
      await _showQueueTarget(tester, find.text(offers));
      expect(find.text(offers).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

Finder _selectedTab(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.selected == true,
  ),
);

Future<void> _pumpQueue(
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
    home: const MerchantOrdersPage(),
  ),
);

Future<void> _tapQueueTarget(WidgetTester tester, Finder target) async {
  await _showQueueTarget(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _showQueueTarget(WidgetTester tester, Finder target) async {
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
