import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_store_setup_draft.dart';
import 'package:pangankita/features/merchant_preview/merchant_surplus_icon.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

const _ink = Color(0xFF102638);
const _muted = Color(0xFF5F6874);
const _green = Color(0xFF096237);
const _cardRadius = BorderRadius.all(Radius.circular(13));
const _photoRadius = BorderRadius.all(Radius.circular(12));
const _noticeRadius = BorderRadius.all(Radius.circular(24));
const _photoWidth = 78.0;
const _photoHeight = 90.0;
const _priceGap = 4.0;
const _surplusTitleSize = 25.0;
const _tabWrapScale = 1.25;
const _selectedIndicatorHeight = 3.0;
const _storeSetupTab = 3;

AppLocalizations _labels(BuildContext context) =>
    context.i18n ?? lookupAppLocalizations(const Locale('id'));

/// A storefront-side surplus screen using local examples only.
class SurplusPage extends StatefulWidget {
  /// Creates the merchant preview without loading real listings or orders.
  const new({super.key});

  @override
  State<SurplusPage> createState() => _SurplusPageState();
}

class _SurplusPageState extends State<SurplusPage> {
  int _tab = 0;
  final _storeDraft = ValueNotifier<MerchantStoreSetupDraft?>(null);

  @override
  void dispose() {
    _storeDraft.dispose();
    super.dispose();
  }

  void _openStoreSetup() => Navigator.pushNamed<void>(
    context,
    AppRoutes.merchantStoreSetupPreview,
    arguments: _storeDraft,
  ).ignore();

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
      toolbarHeight: MediaQuery.textScalerOf(context).scale(kToolbarHeight),
      title: const I18nText('Kelola surplus', maxLines: 2),
      titleTextStyle: const TextStyle(
        fontFamily: PanganKitaTheme.emphasisFontFamily,
        fontSize: _surplusTitleSize,
        fontWeight: FontWeight.w700,
        color: _ink,
      ),
      actions: [
        IconButton(
          tooltip: translateDisplayText(context, 'Toko contoh'),
          onPressed: _openStoreSetup,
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
    bottomNavigationBar: _SellerBottomNav(onStore: _openStoreSetup),
  );
}

class _SellerBottomNav extends StatelessWidget {
  const new({required this.onStore});

  final VoidCallback onStore;

  void _select(BuildContext context, int index) {
    if (index == _storeSetupTab) {
      onStore();
    } else if (index != 0) {
      DemoNotice.show(context, _labels(context).merchantSurplusUnavailableNav);
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    return NavigationBar(
      onDestinationSelected: (index) => _select(context, index),
      destinations: [
        NavigationDestination(
          icon: const MerchantSurplusIcon(selected: false),
          selectedIcon: const MerchantSurplusIcon(selected: true),
          label: labels.merchantSurplusNav,
        ),
        NavigationDestination(
          icon: const Icon(Icons.shopping_bag_outlined),
          label: labels.navOrders,
        ),
        NavigationDestination(
          icon: const Icon(Icons.bar_chart_outlined),
          label: labels.merchantSurplusResultsNav,
        ),
        NavigationDestination(
          icon: const Icon(Icons.storefront_outlined),
          label: labels.merchantSetupNav,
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
      const SizedBox(height: PanganKitaSpacing.xs),
      const I18nText(
        'Pratinjau toko · data dan stok contoh',
        style: TextStyle(color: _muted, fontSize: 12),
      ),
      const SizedBox(height: PanganKitaSpacing.sm),
      I18nText(
        'Senin, 14 Desember 2026',
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: PanganKitaSpacing.sm),
      _OrderAlert(
        onTap: () => DemoNotice.show(
          context,
          'Pesanan toko belum tersedia dalam pratinjau ini.',
        ),
      ),
      const SizedBox(height: PanganKitaSpacing.sm),
      const _ExpiryNotice(),
      const SizedBox(height: PanganKitaSpacing.sm),
      _SurplusTabs(selected: selected, onSelected: onSelected),
      const Divider(height: 1, color: PanganKitaColors.borderNeutral),
      const SizedBox(height: 12),
      if (selected == 0)
        const _ActiveListings()
      else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 34),
          child: Center(
            child: Text(
              selected == 1
                  ? _labels(context).merchantSurplusDraftEmpty
                  : _labels(context).merchantSurplusClosedEmpty,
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

  static const ({int available, int reserved}) _croissant = (
    available: 3,
    reserved: 4,
  );
  static const ({int available, int reserved}) _bread = (
    available: 5,
    reserved: 2,
  );

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    return Column(
      children: [
        _SurplusItem(
          name: labels.merchantSurplusCroissant,
          symbol: Icons.bakery_dining_outlined,
          price: 'Rp15.000',
          oldPrice: 'Rp30.000',
          count: labels.merchantSurplusStock(
            _croissant.available,
            _croissant.reserved,
          ),
        ),
        const Divider(height: 20, color: PanganKitaColors.borderNeutral),
        _SurplusItem(
          name: labels.merchantSurplusChocolateBread,
          symbol: Icons.breakfast_dining_outlined,
          price: 'Rp10.000',
          oldPrice: 'Rp20.000',
          count: labels.merchantSurplusStock(_bread.available, _bread.reserved),
        ),
        const Divider(height: 20, color: PanganKitaColors.borderNeutral),
        const Row(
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
        padding: EdgeInsets.all(PanganKitaSpacing.sm),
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
    padding: const EdgeInsets.symmetric(
      horizontal: PanganKitaSpacing.sm,
      vertical: PanganKitaSpacing.xs,
    ),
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
  Widget build(BuildContext context) {
    final labels = _labels(context);
    final tabs = [
      labels.merchantSurplusActiveTab,
      labels.merchantSurplusDraftTab,
      labels.merchantSurplusClosedTab,
    ];
    final buttons = [
      for (var index = 0; index < tabs.length; index++)
        _SurplusTabButton(
          label: tabs[index],
          selected: selected == index,
          onTap: () => onSelected(index),
        ),
    ];
    final enlarged = MediaQuery.textScalerOf(context).scale(1) > _tabWrapScale;
    if (enlarged) {
      return Wrap(alignment: WrapAlignment.center, children: buttons);
    }
    return Row(
      children: [for (final button in buttons) Expanded(child: button)],
    );
  }
}

class _SurplusTabButton extends StatelessWidget {
  const new({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      selected: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? _green : Colors.transparent,
              width: _selectedIndicatorHeight,
            ),
          ),
        ),
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(
              horizontal: PanganKitaSpacing.sm,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: PanganKitaTheme.emphasisFontFamily,
              color: selected ? _green : _muted,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    ),
  );
}

class _SurplusItem extends StatelessWidget {
  const new({
    required this.name,
    required this.symbol,
    required this.price,
    required this.oldPrice,
    required this.count,
  });

  final String name;
  final IconData symbol;
  final String price;
  final String oldPrice;
  final String count;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Container(
          width: _photoWidth,
          height: _photoHeight,
          decoration: const BoxDecoration(
            color: PanganKitaColors.positiveSurfaceMuted,
            borderRadius: _photoRadius,
          ),
          child: Icon(symbol, color: _green),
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
        runSpacing: PanganKitaSpacing.xs,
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
              fontSize: 11,
            ),
          ),
          const _SurplusSavingsBadge(),
        ],
      ),
      Text(count, style: const TextStyle(color: _ink, fontSize: 12)),
      const I18nText(
        'Ambil 18.00–20.00 WIB',
        style: TextStyle(color: _muted, fontSize: 12),
      ),
    ],
  );
}

class _SurplusSavingsBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: PanganKitaColors.positiveSurface,
      borderRadius: _cardRadius,
    ),
    padding: const EdgeInsets.symmetric(
      horizontal: PanganKitaSpacing.xs,
      vertical: 2,
    ),
    child: const I18nText(
      'Hemat 50%',
      style: TextStyle(
        color: _green,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
