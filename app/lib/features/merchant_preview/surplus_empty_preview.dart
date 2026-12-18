part of 'surplus_page.dart';

const double _emptyGutter = PanganKitaSpacing.md;
const double _emptyGap = PanganKitaSpacing.sm;

class _SurplusEmptyPreview extends StatelessWidget {
  const new({
    required this.drafts,
    required this.onAdd,
    required this.onResume,
    required this.onClosed,
  });

  final ValueNotifier<MerchantOfferDraft?> drafts;
  final VoidCallback onAdd;
  final VoidCallback onResume;
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: drafts,
    builder: (context, draft, _) {
      final copy = _surplusEmptyCopy(context);
      final resume = draft == null ? null : onResume;

      return ListView(
        padding: const EdgeInsets.all(_emptyGutter),
        children: [
          Text(copy.uiDemoStoreMedan, style: const TextStyle(color: _muted)),
          const SizedBox(height: _emptyGutter),
          Text(copy.uiDemoDate, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: _emptyGutter),
          _EmptyPreviewTabs(onResume: resume, onClosed: onClosed),
          const Divider(height: 1),
          const SizedBox(height: PanganKitaSpacing.lg),
          const _EmptyPreviewHeading(),
          const SizedBox(height: _emptyGutter),
          const _EmptyPreviewChecklist(),
          const SizedBox(height: _emptyGutter),
          _EmptyPreviewActions(onAdd: onAdd, onResume: resume),
        ],
      );
    },
  );
}

class _EmptyPreviewTabs extends StatelessWidget {
  const new({required this.onResume, required this.onClosed});

  final VoidCallback? onResume;
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);

    return Row(
      children: [
        Expanded(
          child: Semantics(
            selected: true,
            child: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: _green, width: 2)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: _emptyGap),
                child: Text(
                  copy.merchantEmptyTabActive,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _green,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: TextButton(
            onPressed: onResume,
            child: Text(
              copy.merchantEmptyTabDraft,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Expanded(
          child: TextButton(
            onPressed: onClosed,
            child: Text(
              copy.merchantEmptyTabClosed,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyPreviewHeading extends StatelessWidget {
  const new();

  static const _trayRadius = 43.0;
  static const _traySize = 47.0;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: CircleAvatar(
            radius: _trayRadius,
            backgroundColor: PanganKitaColors.informationSurface,
            child: Icon(Icons.inbox_outlined, color: _green, size: _traySize),
          ),
        ),
        const SizedBox(height: _emptyGutter),
        Semantics(
          header: true,
          child: Text(
            copy.merchantEmptyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: _ink),
          ),
        ),
        const SizedBox(height: _emptyGap),
        Text(
          copy.merchantEmptyNotice,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted),
        ),
      ],
    );
  }
}

class _EmptyPreviewChecklist extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    final rows = [
      (icon: Icons.photo_camera_outlined, text: copy.merchantEmptyPhoto),
      (icon: Icons.schedule, text: copy.merchantEmptyTiming),
      (icon: Icons.inventory_2_outlined, text: copy.merchantEmptyPriceQuantity),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_emptyGutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: _emptyGap,
          children: [
            Semantics(
              header: true,
              child: Text(
                copy.merchantEmptyChecklist,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final (:icon, :text) in rows)
              Row(
                children: [
                  Icon(icon, color: _green),
                  const SizedBox(width: _emptyGap),
                  Expanded(child: Text(text)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPreviewActions extends StatelessWidget {
  const new({required this.onAdd, required this.onResume});

  final VoidCallback onAdd;
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    final resume = onResume;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _emptyGap,
      children: [
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text(copy.merchantEmptyAdd, textAlign: TextAlign.center),
        ),
        if (resume != null) ...[
          OutlinedButton(
            onPressed: resume,
            child: Text(copy.merchantEmptyResume, textAlign: TextAlign.center),
          ),
          Text(
            copy.merchantEmptyReplacementNote,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted),
          ),
        ] else
          Text(
            copy.merchantEmptyNoDraft,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted),
          ),
      ],
    );
  }
}
