import 'package:flutter/material.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_review_data.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';
import 'package:pangankita/shared/format_rupiah.dart';

const Color _ink = PanganKitaColors.inkDeep;
const Color _muted = PanganKitaColors.textSecondaryCool;
const Color _green = PanganKitaColors.brandPrimary;
const double _gutter = PanganKitaSpacing.md;
const double _compact = PanganKitaSpacing.sm;
const _photoSize = 100.0;
const _lineGap = 4.0;
const _radius = BorderRadius.all(Radius.circular(PanganKitaRadii.control));

extension _ReviewLocale on BuildContext {
  AppLocalizations get reviewStrings =>
      i18n ?? lookupAppLocalizations(const Locale('id'));
}

/// A read-only offer review for the local merchant prototype.
class MerchantOfferReviewPage extends StatefulWidget {
  /// Creates the page with the validated Editor values, or an empty state.
  const new({required this.offer, super.key});

  /// Values supplied by the current Editor form, never a published offer.
  final MerchantOfferReviewData? offer;

  @override
  State<MerchantOfferReviewPage> createState() =>
      _MerchantOfferReviewPageState();
}

class _MerchantOfferReviewPageState extends State<MerchantOfferReviewPage> {
  var _checked = false;

  void _confirm(bool? value) => setState(() => _checked = value ?? false);

  void _explainUnavailable() => DemoNotice.show(
    context,
    context.reviewStrings.merchantReviewNotPublished,
  );

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final onPublish = _checked ? _explainUnavailable : null;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const _ReviewHeader(),
            Expanded(
              child: offer == null
                  ? const _MissingOffer()
                  : _ReviewBody(
                      offer: offer,
                      checked: _checked,
                      onChecked: _confirm,
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: offer == null
          ? null
          : _ReviewActions(onPublish: onPublish),
    );
  }
}

class _ReviewHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = context.reviewStrings;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: _compact, end: _gutter),
      child: Row(
        children: [
          const BackButton(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    strings.merchantReviewTitle,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(color: _ink),
                  ),
                ),
                Text(
                  strings.merchantReviewSubtitle,
                  style: const TextStyle(color: _muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MissingOffer extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(_gutter),
      child: Text(
        context.reviewStrings.merchantReviewUnavailable,
        textAlign: TextAlign.center,
      ),
    ),
  );
}

class _ReviewBody extends StatelessWidget {
  const new({
    required this.offer,
    required this.checked,
    required this.onChecked,
  });

  final MerchantOfferReviewData offer;
  final bool checked;
  final ValueChanged<bool?> onChecked;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(_gutter),
    children: [
      const Align(
        alignment: AlignmentDirectional.centerStart,
        child: _DraftBadge(),
      ),
      const SizedBox(height: _gutter),
      _OfferSummary(offer: offer),
      const SizedBox(height: _gutter),
      const _OfferDetails(),
      const SizedBox(height: _compact),
      const _PreviewNote(),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: checked,
        onChanged: onChecked,
        title: Text(context.reviewStrings.merchantReviewConfirm),
      ),
    ],
  );
}

class _DraftBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: PanganKitaColors.informationSurface,
      borderRadius: _radius,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _compact,
        vertical: _lineGap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _compact,
        children: [
          const Icon(Icons.description_outlined, color: _muted),
          Flexible(
            child: Text(
              context.reviewStrings.merchantReviewDraft,
              style: const TextStyle(color: _muted),
            ),
          ),
        ],
      ),
    ),
  );
}

class _OfferSummary extends StatelessWidget {
  const new({required this.offer});

  final MerchantOfferReviewData offer;

  @override
  Widget build(BuildContext context) {
    final strings = context.reviewStrings;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _gutter,
      children: [
        SizedBox.square(
          dimension: _photoSize,
          child: ClipRRect(
            borderRadius: _radius,
            child: Image.asset(
              offer.alternatePhoto
                  ? 'assets/prototype/roti.webp'
                  : 'assets/prototype/store-croissants.webp',
              fit: BoxFit.cover,
              semanticLabel: offer.alternatePhoto
                  ? strings.merchantOfferChocolateBread
                  : strings.merchantOfferCroissant,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _lineGap,
            children: [
              Text(
                offer.name,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: _ink),
              ),
              Text(
                strings.merchantOfferMerchant,
                style: const TextStyle(color: _muted),
              ),
              _PriceSummary(offer: offer),
              Text(
                strings.merchantReviewPackages(offer.packages),
                style: const TextStyle(color: _muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriceSummary extends StatelessWidget {
  const new({required this.offer});

  final MerchantOfferReviewData offer;

  @override
  Widget build(BuildContext context) {
    final strings = context.reviewStrings;
    final original = formatRupiah(offer.originalPrice);
    final surplus = formatRupiah(offer.surplusPrice);
    return Wrap(
      spacing: _compact,
      runSpacing: _lineGap,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          surplus,
          semanticsLabel: [
            strings.merchantOfferSurplusPrice,
            surplus,
          ].join(', '),
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: _green),
        ),
        Text(
          original,
          semanticsLabel: [
            strings.merchantOfferOriginalPrice,
            original,
          ].join(', '),
          style: const TextStyle(
            color: _muted,
            decoration: TextDecoration.lineThrough,
          ),
        ),
        if (offer.savingsPercent > 0)
          DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: _radius,
              color: PanganKitaColors.savingsSurface,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _compact,
                vertical: _lineGap,
              ),
              child: Text(
                strings.merchantOfferSavings(offer.savingsPercent),
                style: const TextStyle(color: _green),
              ),
            ),
          ),
      ],
    );
  }
}

class _OfferDetails extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = context.reviewStrings;
    final details = [
      (icon: Icons.shopping_bag_outlined, label: strings.merchantReviewPickup),
      (
        icon: Icons.soup_kitchen_outlined,
        label: strings.merchantReviewPreparation,
      ),
      (icon: Icons.schedule_outlined, label: strings.merchantReviewConsumeBy),
      (icon: Icons.ac_unit_outlined, label: strings.merchantReviewStorage),
      (icon: Icons.restaurant_outlined, label: strings.merchantReviewAllergens),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            strings.merchantReviewDetails,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: _ink),
          ),
        ),
        const SizedBox(height: _lineGap),
        for (final (:icon, :label) in details)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: _green),
            title: Text(label, style: Theme.of(context).textTheme.titleSmall),
            subtitle: Text(strings.merchantReviewMissing),
            trailing: TextButton(
              onPressed: null,
              child: Text(strings.uiChange),
            ),
          ),
      ],
    );
  }
}

class _PreviewNote extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: PanganKitaColors.borderNeutral),
      borderRadius: _radius,
    ),
    child: Padding(
      padding: const EdgeInsets.all(_compact),
      child: Row(
        spacing: _compact,
        children: [
          const Icon(Icons.lightbulb_outline, color: _muted),
          Expanded(
            child: Text(context.reviewStrings.merchantReviewPreviewNote),
          ),
        ],
      ),
    ),
  );
}

class _ReviewActions extends StatelessWidget {
  const new({required this.onPublish});

  final VoidCallback? onPublish;

  @override
  Widget build(BuildContext context) {
    final strings = context.reviewStrings;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(
        horizontal: _gutter,
        vertical: _compact,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: onPublish,
            child: Text(
              strings.merchantReviewPublish,
              textAlign: TextAlign.center,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              strings.merchantReviewBack,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
