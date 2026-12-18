import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_example.dart';
import 'package:pangankita/i18n/generated/app_localizations.dart';
import 'package:pangankita/i18n/i18n_text.dart';
import 'package:pangankita/shared/demo_notice.dart';
import 'package:pangankita/shared/format_rupiah.dart';

const _ink = Color(0xFF102638);
const _muted = Color(0xFF5F6874);
const _green = Color(0xFF096237);
const _cardRadius = BorderRadius.all(Radius.circular(13));
const _photoRadius = BorderRadius.all(Radius.circular(12));
const _noticeRadius = BorderRadius.all(Radius.circular(24));
const _photoWidth = 82.0;
const _photoHeight = 90.0;
const _priceGap = 6.0;

/// A storefront-side surplus screen using local examples only.
class SurplusPage extends StatefulWidget {
  /// Creates the merchant preview without loading real listings or orders.
  const new({super.key});

  @override
  State<SurplusPage> createState() => _SurplusPageState();
}

class _SurplusPageState extends State<SurplusPage> {
  int _tab = 0;

  void _storeUnavailable() => DemoNotice.show(
    context,
    'Profil toko belum tersedia dalam pratinjau ini.',
  );

  void _createUnavailable() => DemoNotice.show(
    context,
    'Membuat penawaran toko belum tersedia dalam pratinjau ini.',
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        tooltip: translateDisplayText(context, 'Kembali ke Home pembeli'),
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
      ),
      title: const I18nText('Kelola surplus'),
      titleTextStyle: const TextStyle(
        fontFamily: PanganKitaTheme.emphasisFontFamily,
        fontSize: 25,
        fontWeight: FontWeight.w700,
        color: _ink,
      ),
      actions: [
        IconButton(
          tooltip: translateDisplayText(context, 'Toko contoh'),
          onPressed: _storeUnavailable,
          icon: const Icon(Icons.storefront_outlined),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: _SurplusOverview(
              selected: _tab,
              onSelected: (value) => setState(() => _tab = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: FilledButton.icon(
              onPressed: _createUnavailable,
              icon: const Icon(Icons.add),
              label: const I18nText('Tambah makanan'),
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: const _SellerBottomNav(),
  );
}

class _SellerBottomNav extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => NavigationBar(
    onDestinationSelected: (index) {
      if (index == 0) return;
      DemoNotice.show(context, 'Halaman toko ini belum tersedia.');
    },
    destinations: const [
      NavigationDestination(
        icon: Icon(Icons.inventory_2_outlined),
        selectedIcon: Icon(Icons.inventory_2),
        label: 'Surplus',
      ),
      NavigationDestination(
        icon: Icon(Icons.shopping_bag_outlined),
        label: 'Pesanan',
      ),
      NavigationDestination(
        icon: Icon(Icons.bar_chart_outlined),
        label: 'Hasil',
      ),
      NavigationDestination(
        icon: Icon(Icons.storefront_outlined),
        label: 'Toko',
      ),
    ],
  );
}

class _SurplusOverview extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
    children: [
      const I18nText(
        'Toko Roti Sore · Medan',
        style: TextStyle(color: _muted, fontSize: 16),
      ),
      const SizedBox(height: 16),
      const I18nText(
        'Pratinjau toko · data dan stok contoh',
        style: TextStyle(color: _muted, fontSize: 12),
      ),
      const SizedBox(height: 22),
      I18nText(
        'Senin, 14 Desember 2026',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 15),
      _OrderAlert(
        onTap: () => DemoNotice.show(
          context,
          'Pesanan toko belum tersedia dalam pratinjau ini.',
        ),
      ),
      const SizedBox(height: 12),
      const _ExpiryNotice(),
      const SizedBox(height: 22),
      _SurplusTabs(selected: selected, onSelected: onSelected),
      const Divider(height: 1),
      const SizedBox(height: 12),
      if (selected == 0)
        const _ActiveListings()
      else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: Center(
            child: Text(
              selected == 1
                  ? '1 draf contoh · belum dapat diedit'
                  : 'Belum ada penawaran ditutup dalam contoh ini',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted),
            ),
          ),
        ),
    ],
  );
}

class _ActiveListings extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      _SurplusItem(
        name: 'Croissant isi krim',
        image: 'assets/prototype/store-croissants.webp',
        example: MerchantOfferExample.croissant,
      ),
      Divider(height: 20),
      _SurplusItem(
        name: 'Roti isi cokelat',
        image: 'assets/prototype/roti.webp',
        example: MerchantOfferExample.chocolate,
      ),
      Divider(height: 20),
      Row(
        children: [
          Icon(Icons.inventory_2_outlined, color: _muted),
          SizedBox(width: 10),
          Expanded(
            child: I18nText(
              'Total 8 paket tersedia hari ini',
              style: TextStyle(color: _muted),
            ),
          ),
        ],
      ),
    ],
  );
}

class _OrderAlert extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFFFF0C7),
    borderRadius: _cardRadius,
    child: InkWell(
      onTap: onTap,
      borderRadius: _cardRadius,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.shopping_bag_outlined, color: Color(0xFF884316)),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  I18nText(
                    '3 pesanan perlu disiapkan · contoh',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF884316),
                    ),
                  ),
                  I18nText(
                    'Batas terdekat 19.00 WIB',
                    style: TextStyle(color: Color(0xFF884316)),
                  ),
                ],
              ),
            ),
            I18nText(
              'Lihat',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF884316),
              ),
            ),
            Icon(Icons.arrow_forward, size: 18, color: Color(0xFF884316)),
          ],
        ),
      ),
    ),
  );
}

class _ExpiryNotice extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
    decoration: BoxDecoration(
      border: Border.all(color: PanganKitaColors.borderNeutral),
      borderRadius: _noticeRadius,
    ),
    child: const Row(
      children: [
        Icon(Icons.inventory_2_outlined, color: _muted),
        SizedBox(width: 10),
        Expanded(
          child: I18nText(
            '8 paket surplus berakhir pukul 20.00 WIB',
            style: TextStyle(color: _muted),
          ),
        ),
      ],
    ),
  );
}

class _SurplusTabs extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (:index, :label) in [
        (index: 0, label: 'Aktif (2)'),
        (index: 1, label: 'Draf (1)'),
        (index: 2, label: 'Ditutup'),
      ])
        Expanded(
          child: TextButton(
            onPressed: () => onSelected(index),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: PanganKitaTheme.emphasisFontFamily,
                color: selected == index ? _ink : _muted,
                fontWeight: selected == index
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
        ),
    ],
  );
}

class _SurplusItem extends StatelessWidget {
  const new({required this.name, required this.image, required this.example});

  final String name;
  final String image;
  final MerchantOfferExample example;

  void _openDetails(BuildContext context) => Navigator.of(context)
      .pushNamed<void>(
        AppRoutes.merchantOfferManagementPreview,
        arguments: example,
      )
      .ignore();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: _photoRadius,
        child: Image.asset(
          image,
          width: _photoWidth,
          height: _photoHeight,
          fit: BoxFit.cover,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _SurplusItemDetails(
          name: name,
          price: formatRupiah(example.priceRupiah),
          oldPrice: formatRupiah(example.originalPriceRupiah),
          count: '${example.available} tersedia · ${example.reserved} dipesan',
        ),
      ),
      PopupMenuButton<String>(
        tooltip: translateDisplayText(context, 'Opsi penawaran contoh'),
        onSelected: (_) => _openDetails(context),
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'manage',
            child: Text(
              (AppLocalizations.of(context) ??
                      lookupAppLocalizations(const Locale('id')))
                  .merchantManageTitle,
            ),
          ),
        ],
      ),
    ],
  );
}

class _SurplusItemDetails extends StatelessWidget {
  const new({
    required this.name,
    required this.price,
    required this.oldPrice,
    required this.count,
  });

  final String name;
  final String price;
  final String oldPrice;
  final String count;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        style: const TextStyle(
          fontFamily: PanganKitaTheme.emphasisFontFamily,
          fontWeight: FontWeight.w700,
          color: _ink,
          fontSize: 16,
        ),
      ),
      const SizedBox(height: 3),
      Wrap(
        spacing: _priceGap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            price,
            style: const TextStyle(
              fontFamily: PanganKitaTheme.emphasisFontFamily,
              fontWeight: FontWeight.w700,
              color: _green,
            ),
          ),
          Text(
            oldPrice,
            style: const TextStyle(
              decoration: TextDecoration.lineThrough,
              color: _muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
      const I18nText(
        'Hemat 50%',
        style: TextStyle(color: _green, fontSize: 12),
      ),
      Text(count, style: const TextStyle(color: _ink, fontSize: 12)),
      const I18nText(
        'Ambil 18.00–20.00 WIB',
        style: TextStyle(color: _muted, fontSize: 12),
      ),
    ],
  );
}
