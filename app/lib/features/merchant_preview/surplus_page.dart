import 'package:flutter/material.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

part 'surplus_load_failure_preview.dart';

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
  static const _closedTab = 2;
  static const _titleSize = 25.0;
  static const _tallTitleThreshold = 34.0;
  static const _twoLineTitleAllowance = 28.0;

  int _tab = 0;
  bool _showFailure = false;

  void _openFailure() => setState(() => _showFailure = true);

  void _closeFailure() => setState(() => _showFailure = false);

  void _openClosedTab() => setState(() {
    _tab = _closedTab;
    _showFailure = false;
  });

  void _onBack() {
    if (_showFailure) {
      _closeFailure();
    } else {
      Navigator.pop(context);
    }
  }

  double? _failureToolbarHeight(BuildContext context) {
    if (!_showFailure) return null;
    final scaledTitle = MediaQuery.textScalerOf(context).scale(_titleSize);
    return scaledTitle > _tallTitleThreshold
        ? scaledTitle * 2 + _twoLineTitleAllowance
        : null;
  }

  void _storeUnavailable() => DemoNotice.show(
    context,
    'Profil toko belum tersedia dalam pratinjau ini.',
  );

  void _createUnavailable() => DemoNotice.show(
    context,
    'Membuat penawaran toko belum tersedia dalam pratinjau ini.',
  );

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: !_showFailure,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _showFailure) _closeFailure();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: _showFailure
              ? _surplusPreviewCopy(context).merchantFailureBack
              : translateDisplayText(context, 'Kembali ke Home pembeli'),
          onPressed: _onBack,
          icon: const Icon(Icons.arrow_back),
        ),
        toolbarHeight: _failureToolbarHeight(context),
        title: I18nText('Kelola surplus', maxLines: _showFailure ? 2 : null),
        titleTextStyle: const TextStyle(
          fontFamily: PanganKitaTheme.emphasisFontFamily,
          fontSize: _titleSize,
          fontWeight: FontWeight.w700,
          color: _ink,
        ),
        actions: [
          if (!_showFailure) ...[
            IconButton(
              tooltip: translateDisplayText(context, 'Toko contoh'),
              onPressed: _storeUnavailable,
              icon: const Icon(Icons.storefront_outlined),
            ),
            _SurplusPreviewMenu(onOpen: _openFailure),
          ],
        ],
      ),
      body: SafeArea(
        child: _showFailure
            ? _SurplusLoadFailurePreview(
                onRetry: _closeFailure,
                onClosed: _openClosedTab,
              )
            : _SurplusNormalPanel(
                selected: _tab,
                onSelected: (value) => setState(() => _tab = value),
                onCreate: _createUnavailable,
              ),
      ),
      bottomNavigationBar: _SellerBottomNav(failurePreview: _showFailure),
    ),
  );
}

enum _SurplusPreviewOption { loadFailure }

class _SurplusPreviewMenu extends StatelessWidget {
  const new({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusPreviewCopy(context);

    return PopupMenuButton<_SurplusPreviewOption>(
      tooltip: copy.merchantFailureMenu,
      onSelected: (_) => onOpen(),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _SurplusPreviewOption.loadFailure,
          child: Text(copy.merchantFailureEntry),
        ),
      ],
    );
  }
}

class _SurplusNormalPanel extends StatelessWidget {
  const new({
    required this.selected,
    required this.onSelected,
    required this.onCreate,
  });

  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: _SurplusOverview(selected: selected, onSelected: onSelected),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        child: FilledButton.icon(
          onPressed: onCreate,
          icon: const Icon(Icons.add),
          label: const I18nText('Tambah makanan'),
        ),
      ),
    ],
  );
}

AppLocalizations _surplusPreviewCopy(BuildContext context) =>
    context.i18n ?? lookupAppLocalizations(const Locale('id'));

class _SellerBottomNav extends StatelessWidget {
  const new({required this.failurePreview});

  final bool failurePreview;

  void _showUnavailable(BuildContext context, int index) {
    if (index == 0) return;
    final message = failurePreview
        ? _surplusPreviewCopy(context).merchantFailureOtherArea
        : 'Halaman toko ini belum tersedia.';
    DemoNotice.show(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final copy = failurePreview ? _surplusPreviewCopy(context) : null;

    return NavigationBar(
      onDestinationSelected: (index) => _showUnavailable(context, index),
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.inventory_2_outlined),
          selectedIcon: const Icon(Icons.inventory_2),
          label: copy?.merchantFailureNavSurplus ?? 'Surplus',
        ),
        NavigationDestination(
          icon: const Icon(Icons.shopping_bag_outlined),
          label: copy?.navOrders ?? 'Pesanan',
        ),
        NavigationDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          label: copy?.merchantFailureNavResults ?? 'Hasil',
        ),
        NavigationDestination(
          icon: const Icon(Icons.storefront_outlined),
          label: copy?.merchantFailureNavStore ?? 'Toko',
        ),
      ],
    );
  }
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
        price: 'Rp15.000',
        oldPrice: 'Rp30.000',
        count: '3 tersedia · 4 dipesan',
      ),
      Divider(height: 20),
      _SurplusItem(
        name: 'Roti isi cokelat',
        image: 'assets/prototype/roti.webp',
        price: 'Rp10.000',
        oldPrice: 'Rp20.000',
        count: '5 tersedia · 2 dipesan',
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
  const new({
    required this.name,
    required this.image,
    required this.price,
    required this.oldPrice,
    required this.count,
  });

  final String name;
  final String image;
  final String price;
  final String oldPrice;
  final String count;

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
          price: price,
          oldPrice: oldPrice,
          count: count,
        ),
      ),
      PopupMenuButton<String>(
        tooltip: translateDisplayText(context, 'Opsi penawaran contoh'),
        onSelected: (_) => DemoNotice.show(
          context,
          'Mengelola penawaran belum tersedia dalam pratinjau ini.',
        ),
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'edit', child: I18nText('Edit penawaran')),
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
