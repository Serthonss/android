part of 'merchant_offer_management_page.dart';

class _MerchantOfferManagementDetails extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    return Column(
      spacing: PanganKitaSpacing.sm,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            labels.merchantManageDetails,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        _DetailRow(icon: Icons.schedule, label: labels.merchantManagePickup),
        _DetailRow(
          icon: Icons.event_outlined,
          label: labels.merchantManageConsume,
        ),
        _DetailRow(
          icon: Icons.info_outline,
          label: labels.merchantManageStorage,
        ),
      ],
    );
  }
}

class _OfferCounts extends StatelessWidget {
  const new({required this.example});

  final MerchantOfferExample example;

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    return Card(
      margin: const EdgeInsets.only(bottom: PanganKitaSpacing.md),
      shape: _panelShape,
      color: Colors.white,
      child: Padding(
        padding: _panelPadding,
        child: Column(
          children: [
            _OfferCounters(example: example),
            const Divider(color: PanganKitaColors.borderNeutral),
            Text(
              labels.merchantManageSampleStats,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferCounters extends StatelessWidget {
  const new({required this.example});

  final MerchantOfferExample example;

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OfferCount(
          icon: Icons.inventory_2_outlined,
          label: labels.merchantManageAvailable,
          count: example.available,
        ),
        _OfferCount(
          icon: Icons.shopping_bag_outlined,
          label: labels.merchantManageReserved,
          count: example.reserved,
        ),
        _OfferCount(
          icon: Icons.task_alt_outlined,
          label: labels.merchantManagePickedUp,
          count: 0,
        ),
      ],
    );
  }
}

class _OfferCount extends StatelessWidget {
  const new({required this.icon, required this.label, required this.count});

  final IconData icon;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      spacing: PanganKitaSpacing.xs,
      children: [
        Icon(icon, color: PanganKitaColors.inkDeep),
        Text(label, textAlign: TextAlign.center),
        Text(count.toString(), style: Theme.of(context).textTheme.titleMedium),
      ],
    ),
  );
}

class _DetailRow extends StatelessWidget {
  const new({required this.icon, required this.label});

  final IconData icon;
  final String label;

  static const _iconSize = 18.0;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: _iconSize),
      const SizedBox(width: PanganKitaSpacing.sm),
      Expanded(child: Text(label)),
    ],
  );
}

class _PauseConfirmation extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(PanganKitaSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: PanganKitaSpacing.sm,
          children: [
            Text(
              labels.merchantManagePauseQuestion,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(labels.merchantManagePauseExplanation),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                labels.merchantManagePause,
                textAlign: TextAlign.center,
              ),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                labels.merchantManageCancel,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
