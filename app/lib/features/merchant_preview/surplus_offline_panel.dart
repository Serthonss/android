part of 'surplus_page.dart';

class _SurplusOfflinePanel extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    return Column(
      children: [
        _OfflineOffer(
          title: copy.merchantConnectivityCroissant,
          stock: copy.merchantConnectivityThree,
          illustration: Icons.bakery_dining_outlined,
        ),
        const Divider(color: PanganKitaColors.borderNeutral),
        _OfflineOffer(
          title: copy.merchantConnectivityChocolate,
          stock: copy.merchantConnectivityFive,
          illustration: Icons.breakfast_dining_outlined,
        ),
      ],
    );
  }
}

class _OfflineBanner extends StatelessWidget {
  const new({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    return Card(
      color: PanganKitaColors.urgencySurface,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: PanganKitaSpacing.sm),
        child: Row(
          children: [
            const Icon(Icons.cloud_off_outlined, color: _ink),
            const SizedBox(width: PanganKitaSpacing.sm),
            Expanded(child: _OfflineStatus(copy: copy)),
            TextButton(
              onPressed: onRetry,
              child: Text(
                copy.merchantConnectivityRetry,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineStatus extends StatelessWidget {
  const new({required this.copy});

  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: PanganKitaSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          copy.merchantConnectivityOfflineTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Text(
          copy.merchantConnectivityOfflineSubtitle,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _OfflineOffer extends StatelessWidget {
  const new({
    required this.title,
    required this.stock,
    required this.illustration,
  });

  final String title;
  final String stock;
  final IconData illustration;

  static const _illustrationSize = 36.0;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      DecoratedBox(
        decoration: const BoxDecoration(
          color: PanganKitaColors.positiveSurfaceMuted,
          borderRadius: BorderRadius.all(
            Radius.circular(PanganKitaRadii.control),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(PanganKitaSpacing.md),
          child: Icon(illustration, size: _illustrationSize, color: _green),
        ),
      ),
      const SizedBox(width: PanganKitaSpacing.sm),
      Expanded(
        child: _OfflineOfferDetails(title: title, stock: stock),
      ),
    ],
  );
}

class _OfflineOfferDetails extends StatelessWidget {
  const new({required this.title, required this.stock});

  final String title;
  final String stock;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    final fonts = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: PanganKitaSpacing.xs,
      children: [
        Text(title, style: fonts.titleMedium),
        Text(stock, style: fonts.bodyMedium?.copyWith(color: _green)),
        Text(copy.merchantConnectivityPickup, style: fonts.bodySmall),
        _OfflineStockNotice(label: copy.merchantConnectivityReadOnly),
      ],
    );
  }
}

class _OfflineStockNotice extends StatelessWidget {
  const new({required this.label});

  final String label;

  static const _iconSize = 18.0;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: PanganKitaColors.surfaceContainerLow,
      borderRadius: BorderRadius.all(Radius.circular(PanganKitaRadii.control)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(PanganKitaSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline, size: _iconSize),
          const SizedBox(width: PanganKitaSpacing.xs),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    ),
  );
}

class _OfflineDraftActions extends StatelessWidget {
  const new({required this.onCreate, required this.onResume});

  final VoidCallback onCreate;
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    final resume = onResume;
    return Card(
      color: PanganKitaColors.positiveSurface,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(PanganKitaSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: PanganKitaSpacing.xs,
          children: [
            _OfflineDraftIntro(copy: copy),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(
                copy.merchantConnectivityDraftAction,
                textAlign: TextAlign.center,
              ),
            ),
            if (resume != null)
              OutlinedButton(
                onPressed: resume,
                child: Text(
                  copy.merchantEmptyResume,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OfflineDraftIntro extends StatelessWidget {
  const new({required this.copy});

  final AppLocalizations copy;

  @override
  Widget build(BuildContext context) {
    final fonts = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.description_outlined, color: _green),
        const SizedBox(width: PanganKitaSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                copy.merchantConnectivityDraftTitle,
                style: fonts.titleSmall,
              ),
              Text(copy.merchantConnectivityDraftNote, style: fonts.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
