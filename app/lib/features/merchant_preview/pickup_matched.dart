part of 'merchant_pickup_verification_page.dart';

const _imageSize = 78.0;
const _noticeInset = 13.0;
const _noticeBorderAlpha = .24;
const _detailIconSize = 19.0;
const _codeFontSize = 20.0;
const _minimumTapTarget = 48.0;
const _checkFontSize = 14.0;
const _disclaimerFontSize = 12.0;
const _heroIconSize = 78.0;
const Color _bodyInk = PanganKitaColors.inkDeep;
const Color _green = PanganKitaColors.brandPrimaryStrong;
const _coldSurface = Color(0xFFE1F0FA);
const _coldInk = Color(0xFF145475);

class _PickupMatched extends StatefulWidget {
  const new({required this.onChangeCode, required this.onConfirm});

  final VoidCallback onChangeCode;
  final VoidCallback onConfirm;

  @override
  State<_PickupMatched> createState() => _PickupMatchedState();
}

class _PickupMatchedState extends State<_PickupMatched> {
  var _foodMatches = false;
  var _paymentReceived = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _PickupNotice(
        icon: Icons.check_circle_rounded,
        child: I18nText('Kode cocok · Pesanan #DEMO-1042'),
      ),
      const SizedBox(height: _pageGutter),
      const _SampleOrderCard(),
      const SizedBox(height: _pageGutter),
      _MatchedDetails(onChangeCode: widget.onChangeCode),
      const SizedBox(height: _pageGutter),
      const _PickupNotice(
        icon: Icons.ac_unit,
        color: _coldInk,
        background: _coldSurface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            I18nText('Serahkan tetap dingin'),
            I18nText(
              'Contoh catatan toko: konsumsi sebelum 21.00 WIB.',
              style: TextStyle(fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
      const SizedBox(height: _itemSpacing),
      _PickupChecklist(
        food: _foodMatches,
        payment: _paymentReceived,
        onFoodChanged: (value) => setState(() => _foodMatches = value ?? false),
        onPaymentChanged: (value) =>
            setState(() => _paymentReceived = value ?? false),
      ),
      _MatchedFooter(
        onConfirm: _foodMatches && _paymentReceived ? widget.onConfirm : null,
        onChangeCode: widget.onChangeCode,
      ),
    ],
  );
}

class _MatchedFooter extends StatelessWidget {
  const new({required this.onConfirm, required this.onChangeCode});

  final VoidCallback? onConfirm;
  final VoidCallback onChangeCode;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Divider(color: PanganKitaColors.borderNeutral),
      const I18nText(
        'Simulasi saja. Tidak mengubah pesanan.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: PanganKitaColors.textSecondaryCool,
          fontSize: _disclaimerFontSize,
        ),
      ),
      const SizedBox(height: _pageGutter),
      FilledButton(
        onPressed: onConfirm,
        child: const I18nText('Simulasikan penyerahan'),
      ),
      const SizedBox(height: _itemSpacing),
      OutlinedButton(
        onPressed: onChangeCode,
        child: const I18nText('Periksa kode lain'),
      ),
    ],
  );
}

class _PickupChecklist extends StatelessWidget {
  const new({
    required this.food,
    required this.payment,
    required this.onFoodChanged,
    required this.onPaymentChanged,
  });

  final bool food;
  final bool payment;
  final ValueChanged<bool?> onFoodChanged;
  final ValueChanged<bool?> onPaymentChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        minTileHeight: _minimumTapTarget,
        visualDensity: VisualDensity.compact,
        value: food,
        title: const I18nText(
          'Jumlah dan makanan contoh sudah sesuai.',
          style: TextStyle(fontSize: _checkFontSize),
        ),
        onChanged: onFoodChanged,
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        minTileHeight: _minimumTapTarget,
        visualDensity: VisualDensity.compact,
        value: payment,
        title: const I18nText(
          'Pembayaran contoh sudah diterima.',
          style: TextStyle(fontSize: _checkFontSize),
        ),
        onChanged: onPaymentChanged,
      ),
    ],
  );
}

class _MatchedDetails extends StatelessWidget {
  const new({required this.onChangeCode});

  final VoidCallback onChangeCode;

  @override
  Widget build(BuildContext context) => _PickupCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(child: I18nText('Kode verifikasi')),
            const SizedBox(width: _itemSpacing),
            Flexible(
              child: Text(
                _shownMatchingCode,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: _bodyInk,
                  fontSize: _codeFontSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(onPressed: onChangeCode, child: const I18nText('Ubah')),
          ],
        ),
        const Divider(color: PanganKitaColors.borderNeutral),
        const _DetailLine(
          icon: Icons.schedule,
          label: 'Jadwal ambil',
          value: '18.00 – 19.00 WIB',
        ),
        const Divider(color: PanganKitaColors.borderNeutral),
        const _DetailLine(
          icon: Icons.payments_outlined,
          label: 'Pembayaran di toko',
          value: 'Rp30.000 · belum dibayar',
        ),
      ],
    ),
  );
}

class _SampleOrderCard extends StatelessWidget {
  const new({this.showStatus = true});

  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return _PickupCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(
              Radius.circular(PanganKitaRadii.control),
            ),
            child: SizedBox.square(
              dimension: _imageSize,
              child: Image.asset(
                'assets/prototype/store-croissants.webp',
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
          const SizedBox(width: _pageGutter),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                I18nText(
                  'Nadia (contoh)',
                  style: type.titleLarge?.copyWith(color: _bodyInk),
                ),
                I18nText(
                  '2 paket · Croissant isi krim',
                  style: type.titleSmall?.copyWith(color: _green),
                ),
                if (showStatus) const I18nText('Siap diambil (contoh)'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickupCard extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(_pageGutter), child: child),
  );
}

class _PickupNotice extends StatelessWidget {
  const new({
    required this.icon,
    required this.child,
    this.color = _green,
    this.background = PanganKitaColors.positiveSurface,
  });

  final IconData icon;
  final Widget child;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      border: Border.all(color: color.withValues(alpha: _noticeBorderAlpha)),
      borderRadius: const BorderRadius.all(
        Radius.circular(PanganKitaRadii.control),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(_noticeInset),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: _itemSpacing),
          Expanded(
            child: DefaultTextStyle.merge(
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
              child: child,
            ),
          ),
        ],
      ),
    ),
  );
}

class _DetailLine extends StatelessWidget {
  const new({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: _green, size: _detailIconSize),
      const SizedBox(width: _itemSpacing),
      Expanded(
        child: I18nText(label, style: const TextStyle(color: _bodyInk)),
      ),
      const SizedBox(width: _itemSpacing),
      Expanded(
        child: I18nText(
          value,
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

class _StatusHero extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.positive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool positive;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: _itemSpacing),
      Icon(
        icon,
        size: _heroIconSize,
        color: positive ? _green : PanganKitaColors.textSecondaryCool,
      ),
      const SizedBox(height: _pageGutter),
      Semantics(
        header: true,
        liveRegion: true,
        child: I18nText(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge
              ?.copyWith(color: positive ? _green : _bodyInk),
        ),
      ),
      const SizedBox(height: _itemSpacing),
      I18nText(subtitle, textAlign: TextAlign.center),
    ],
  );
}
