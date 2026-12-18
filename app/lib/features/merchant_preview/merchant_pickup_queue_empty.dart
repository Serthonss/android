part of 'merchant_orders_page.dart';

const _queueIllustrationSize = 88.0;
const _queueBagSize = 78.0;
const _queueCheckOffset = 16.0;
const _queueCheckSize = 27.0;

class _MerchantPickupQueueEmpty extends StatelessWidget {
  const new({required this.onViewCompleted});

  final VoidCallback onViewCompleted;

  @override
  Widget build(BuildContext context) {
    final labels = _queueLabels(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: PanganKitaSpacing.lg),
        const ExcludeSemantics(child: _EmptyQueueIllustration()),
        const SizedBox(height: PanganKitaSpacing.md),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(
            labels.merchantQueueEmptyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: PanganKitaSpacing.sm),
        Text(
          labels.merchantQueueEmptyDetails,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted),
        ),
        const SizedBox(height: PanganKitaSpacing.lg),
        _EmptyQueueNotice(label: labels.merchantQueueEmptyNote),
        const SizedBox(height: PanganKitaSpacing.lg),
        OutlinedButton(
          onPressed: onViewCompleted,
          child: Text(
            labels.merchantQueueViewCompleted,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: PanganKitaSpacing.xs),
        TextButton(
          onPressed: () => Navigator.pushReplacementNamed<void, void>(
            context,
            AppRoutes.merchantSurplusPreview,
          ).ignore(),
          child: Text(
            labels.merchantQueueManageOffers,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class _EmptyQueueIllustration extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox.square(
      dimension: _queueIllustrationSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shopping_bag_outlined, size: _queueBagSize, color: _green),
          Padding(
            padding: EdgeInsets.only(top: _queueCheckOffset),
            child: Icon(Icons.check, size: _queueCheckSize, color: _green),
          ),
        ],
      ),
    ),
  );
}

class _EmptyQueueNotice extends StatelessWidget {
  const new({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: PanganKitaColors.positiveSurface,
      borderRadius: BorderRadius.all(Radius.circular(PanganKitaRadii.card)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(PanganKitaSpacing.md),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: _green),
          const SizedBox(width: PanganKitaSpacing.sm),
          Expanded(
            child: Text(label, style: const TextStyle(color: _ink)),
          ),
        ],
      ),
    ),
  );
}
