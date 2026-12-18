import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

/// Navigation for the available merchant-side preview pages.
class MerchantBottomNavigation extends StatelessWidget {
  /// Marks [selectedIndex] as selected in the merchant preview.
  const new({required this.selectedIndex, super.key});

  /// Zero selects Surplus; one selects Pesanan.
  final int selectedIndex;

  void _selectDestination(BuildContext context, int index) {
    if (index == selectedIndex) return;
    if (index == 0 || index == 1) {
      Navigator.pushReplacementNamed(
        context,
        index == 0
            ? AppRoutes.merchantSurplusPreview
            : AppRoutes.merchantOrdersPreview,
      ).ignore();
    } else {
      DemoNotice.show(context, 'Halaman toko ini belum tersedia.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.i18n ?? lookupAppLocalizations(const Locale('id'));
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
          label: strings.uiOrders,
        ),
        NavigationDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          label: strings.merchantNavResults,
        ),
        NavigationDestination(
          icon: const Icon(Icons.storefront_outlined),
          label: strings.uiStores,
        ),
      ],
    );
  }
}
