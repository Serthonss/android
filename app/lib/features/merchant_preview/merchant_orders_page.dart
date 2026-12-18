import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_bottom_navigation.dart';
import 'package:pangankita/i18n/i18n_text.dart';
import 'package:pangankita/shared/demo_notice.dart';

const _ink = Color(0xFF142638);
const _muted = Color(0xFF5B6573);
const _green = Color(0xFF0D5D38);
const _amber = Color(0xFFD38A24);
const _cardRadius = BorderRadius.all(Radius.circular(18));
const _imageRadius = BorderRadius.all(Radius.circular(12));
const _imageSize = 82.0;
const _checkButtonWidth = 128.0;
const _sortRadius = BorderRadius.all(Radius.circular(30));

/// Displays illustrative merchant orders without changing order state.
class MerchantOrdersPage extends StatefulWidget {
  /// Creates a local merchant order queue preview.
  const new({super.key});

  @override
  State<MerchantOrdersPage> createState() => _MerchantOrdersPageState();
}

class _MerchantOrdersPageState extends State<MerchantOrdersPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        children: [
          const _OrdersHeader(),
          const SizedBox(height: 23),
          I18nText(
            'Senin, 14 Desember 2026',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          _OrderTabs(
            selected: _tab,
            onSelected: (value) => setState(() => _tab = value),
          ),
          const Divider(height: 1),
          const SizedBox(height: 18),
          if (_tab == 0)
            const _PreparingOrders()
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 56),
              child: Center(
                child: Text(
                  _tab == 1
                      ? 'Belum ada pesanan siap diambil dalam contoh ini.'
                      : 'Belum ada pesanan selesai dalam contoh ini.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted),
                ),
              ),
            ),
        ],
      ),
    ),
    bottomNavigationBar: const MerchantBottomNavigation(selectedIndex: 1),
  );
}

class _OrdersHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: I18nText(
              'Pesanan toko',
              style: Theme.of(context).textTheme.headlineLarge
                  ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(
            width: _checkButtonWidth,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed<void>(
                context,
                AppRoutes.merchantPickupVerificationPreview,
              ).ignore(),
              icon: const Icon(Icons.qr_code_scanner),
              label: const I18nText('Cek kode'),
            ),
          ),
        ],
      ),
      const SizedBox(height: 3),
      const I18nText(
        'Toko Roti Sore · Medan',
        style: TextStyle(color: _muted, fontSize: 15),
      ),
      const SizedBox(height: 6),
      const I18nText(
        'Pratinjau toko · semua pesanan adalah contoh',
        style: TextStyle(color: _muted, fontSize: 12),
      ),
    ],
  );
}

class _OrderTabs extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (:index, :label) in [
        (index: 0, label: 'Disiapkan (2)'),
        (index: 1, label: 'Siap Diambil'),
        (index: 2, label: 'Selesai'),
      ])
        Expanded(
          child: TextButton(
            onPressed: () => onSelected(index),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: PanganKitaTheme.emphasisFontFamily,
                color: selected == index ? _green : _muted,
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

class _PreparingOrders extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SortLabel(),
      SizedBox(height: 25),
      _DeadlineLabel(time: '19.00'),
      SizedBox(height: 12),
      _OrderCard(
        product: '2 × Croissant isi krim',
        image: 'assets/prototype/store-croissants.webp',
        price: 'Rp30.000',
        highlighted: true,
      ),
      SizedBox(height: 25),
      _DeadlineLabel(time: '20.00'),
      SizedBox(height: 12),
      _OrderCard(
        product: '1 × Roti isi cokelat',
        image: 'assets/prototype/roti.webp',
        price: 'Rp10.000',
        highlighted: false,
      ),
    ],
  );
}

class _SortLabel extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: const BoxDecoration(
      color: Color(0xFFF1F2F3),
      borderRadius: _sortRadius,
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.swap_vert, size: 19, color: _ink),
        SizedBox(width: 6),
        Flexible(
          child: I18nText(
            'Urutkan: Batas pengambilan terdekat',
            style: TextStyle(color: _ink, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}

class _DeadlineLabel extends StatelessWidget {
  const new({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.hourglass_bottom, color: _amber),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          'Batas pengambilan: Sebelum $time WIB',
          style: const TextStyle(
            color: _ink,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    ],
  );
}

class _OrderCard extends StatelessWidget {
  const new({
    required this.product,
    required this.image,
    required this.price,
    required this.highlighted,
  });

  final String product;
  final String image;
  final String price;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: _cardRadius,
      border: Border.all(color: PanganKitaColors.borderNeutral),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _OrderCardHeader(product: product, image: image, price: price),
        const SizedBox(height: 14),
        if (highlighted)
          FilledButton(
            onPressed: () => _showUnavailable(context),
            child: const I18nText('Tandai siap diambil'),
          )
        else
          OutlinedButton(
            onPressed: () => _showUnavailable(context),
            child: const I18nText('Tandai siap diambil'),
          ),
      ],
    ),
  );

  void _showUnavailable(BuildContext context) => DemoNotice.show(
    context,
    'Status pesanan tidak dapat diubah dalam pratinjau offline.',
  );
}

class _OrderCardHeader extends StatelessWidget {
  const new({required this.product, required this.image, required this.price});

  final String product;
  final String image;
  final String price;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: _imageRadius,
        child: SizedBox.square(
          dimension: _imageSize,
          child: Image.asset(image, fit: BoxFit.cover),
        ),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: _OrderSummary(product: product, price: price),
      ),
      IconButton(
        tooltip: translateDisplayText(context, 'Chat pesanan contoh'),
        onPressed: () => DemoNotice.show(
          context,
          'Chat pesanan toko belum tersedia dalam pratinjau ini.',
        ),
        icon: const Icon(Icons.chat_bubble_outline),
      ),
    ],
  );
}

class _OrderSummary extends StatelessWidget {
  const new({required this.product, required this.price});

  final String product;
  final String price;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const I18nText(
        'Pesanan contoh · pembeli contoh',
        style: TextStyle(color: _muted, fontSize: 11),
      ),
      const SizedBox(height: 3),
      Text(
        product,
        style: const TextStyle(
          fontFamily: PanganKitaTheme.emphasisFontFamily,
          color: _ink,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
      Text(
        '$price · metode bayar belum tersedia',
        style: const TextStyle(color: _muted, fontSize: 11),
      ),
    ],
  );
}
