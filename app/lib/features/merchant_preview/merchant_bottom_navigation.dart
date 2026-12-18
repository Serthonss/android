import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

/// Navigation for the available merchant-side preview pages.
class MerchantBottomNavigation extends StatelessWidget {
  /// Marks [selectedIndex] as selected in the merchant preview.
  const new({required this.selectedIndex, super.key});

  /// Zero selects Surplus, one Pesanan, and two Hasil.
  final int selectedIndex;

  AppLocalizations _strings(BuildContext context) =>
      context.i18n ?? lookupAppLocalizations(const Locale('id'));

  void _selectDestination(BuildContext context, int index) {
    if (index == selectedIndex) return;
    if (index >= 0 && index <= 2) {
      Navigator.pushReplacementNamed(context, switch (index) {
        0 => AppRoutes.merchantSurplusPreview,
        1 => AppRoutes.merchantOrdersPreview,
        _ => AppRoutes.merchantResultsPreview,
      }).ignore();
    } else {
      DemoNotice.show(context, _strings(context).merchantNavUnavailable);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = _strings(context);
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) => _selectDestination(context, index),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.inventory_2_outlined),
          selectedIcon: const Icon(Icons.inventory_2),
          label: strings.merchantNavSurplus,
        ),
        NavigationDestination(
          icon: const Icon(Icons.shopping_bag_outlined),
          selectedIcon: const Icon(Icons.shopping_bag),
          label: strings.navOrders,
        ),
        NavigationDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          label: strings.merchantNavResults,
        ),
        NavigationDestination(
          icon: const Icon(Icons.storefront_outlined),
          label: strings.merchantNavStore,
        ),
      ],
    );
  }
}
