part of 'merchant_offer_management_page.dart';

const _panelPadding = EdgeInsets.all(12);
const _panelShape = RoundedRectangleBorder(
  side: BorderSide(color: PanganKitaColors.borderNeutral),
  borderRadius: BorderRadius.all(Radius.circular(PanganKitaRadii.control)),
);

class _MerchantOfferManagementSections extends StatelessWidget {
  const new({
    required this.example,
    required this.paused,
    required this.noticeVisible,
    required this.onDismiss,
    required this.onToggle,
  });

  final MerchantOfferExample example;
  final bool paused;
  final bool noticeVisible;
  final VoidCallback onDismiss;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: PanganKitaSpacing.md,
        vertical: PanganKitaSpacing.sm,
      ),
      children: [
        _OfferContext(labels: labels),
        if (noticeVisible) _OfferNotice(paused: paused, onDismiss: onDismiss),
        _OfferSummary(example: example, paused: paused),
        _OfferCounts(example: example),
        const _MerchantOfferManagementDetails(),
        const SizedBox(height: PanganKitaSpacing.md),
        FilledButton(
          onPressed: onToggle,
          child: Text(
            paused ? labels.merchantManageResume : labels.merchantManagePause,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: PanganKitaSpacing.sm),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(labels.merchantManageBack, textAlign: TextAlign.center),
        ),
        const SizedBox(height: PanganKitaSpacing.md),
      ],
    );
  }
}

class _OfferContext extends StatelessWidget {
  const new({required this.labels});

  final AppLocalizations labels;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PanganKitaSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labels.merchantManageMerchant,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: PanganKitaSpacing.xs),
        Text(
          labels.merchantManageDemo,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: PanganKitaColors.textSecondaryCool),
        ),
      ],
    ),
  );
}

class _OfferNotice extends StatelessWidget {
  const new({required this.paused, required this.onDismiss});

  final bool paused;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    final ink = paused
        ? PanganKitaColors.textPrimary
        : PanganKitaColors.brandPrimaryStrong;
    return Card(
      margin: const EdgeInsets.only(bottom: PanganKitaSpacing.md),
      color: paused
          ? PanganKitaColors.urgencySurface
          : PanganKitaColors.positiveSurface,
      shape: _panelShape,
      child: Padding(
        padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
        child: Row(
          children: [
            Icon(
              paused ? Icons.pause_circle_outline : Icons.check_circle_outline,
              color: ink,
            ),
            const SizedBox(width: PanganKitaSpacing.sm),
            Expanded(
              child: _NoticeText(paused: paused, ink: ink),
            ),
            IconButton(
              tooltip: labels.merchantManageDismiss,
              icon: const Icon(Icons.close),
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeText extends StatelessWidget {
  const new({required this.paused, required this.ink});

  final bool paused;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    final type = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          paused
              ? labels.merchantManagePausedTitle
              : labels.merchantManageActiveTitle,
          style: type.titleSmall?.copyWith(color: ink),
        ),
        Text(
          paused
              ? labels.merchantManagePausedDescription
              : labels.merchantManageActiveDescription,
          style: type.bodySmall?.copyWith(color: ink),
        ),
      ],
    );
  }
}

class _OfferSummary extends StatelessWidget {
  const new({required this.example, required this.paused});

  final MerchantOfferExample example;
  final bool paused;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PanganKitaSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FoodIllustration(),
        const SizedBox(width: PanganKitaSpacing.sm),
        Expanded(
          child: _OfferSummaryText(example: example, paused: paused),
        ),
      ],
    ),
  );
}

class _FoodIllustration extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: PanganKitaColors.positiveSurfaceMuted,
      borderRadius: BorderRadius.all(Radius.circular(PanganKitaRadii.control)),
    ),
    child: Padding(
      padding: EdgeInsets.all(PanganKitaSpacing.md),
      child: Icon(
        Icons.bakery_dining_outlined,
        size: 45,
        color: PanganKitaColors.brandPrimaryStrong,
      ),
    ),
  );
}

class _OfferSummaryText extends StatelessWidget {
  const new({required this.example, required this.paused});

  final MerchantOfferExample example;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    final type = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: PanganKitaSpacing.xs,
      children: [
        Text(
          example == MerchantOfferExample.croissant
              ? labels.merchantManageCroissant
              : labels.merchantManageChocolate,
          style: type.titleLarge,
        ),
        _OfferPrices(example: example),
        DecoratedBox(
          decoration: BoxDecoration(
            color: paused
                ? PanganKitaColors.urgencySurface
                : PanganKitaColors.positiveSurface,
            borderRadius: const BorderRadius.all(
              Radius.circular(PanganKitaRadii.control),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              paused
                  ? labels.merchantManagePaused
                  : labels.merchantManageActive,
              style: type.bodySmall,
            ),
          ),
        ),
      ],
    );
  }
}

class _OfferPrices extends StatelessWidget {
  const new({required this.example});

  final MerchantOfferExample example;

  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return Wrap(
      spacing: PanganKitaSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          formatRupiah(example.priceRupiah),
          style: type.titleMedium?.copyWith(
            color: PanganKitaColors.brandPrimaryStrong,
          ),
        ),
        Text(
          formatRupiah(example.originalPriceRupiah),
          style: type.bodySmall?.copyWith(
            color: PanganKitaColors.textSecondaryCool,
            decoration: TextDecoration.lineThrough,
          ),
        ),
      ],
    );
  }
}
