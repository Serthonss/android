part of 'surplus_page.dart';

class _SurplusConnectivityPreview extends StatelessWidget {
  const new({
    required this.drafts,
    required this.onCreate,
    required this.onResume,
    required this.onClosed,
    this.onRetry,
  });

  final ValueNotifier<MerchantOfferDraft?> drafts;
  final VoidCallback onCreate;
  final VoidCallback onResume;
  final VoidCallback onClosed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: drafts,
    builder: (context, draft, _) => _ConnectivityFrame(
      onCreate: onCreate,
      onResume: draft == null ? null : onResume,
      onClosed: onClosed,
      onRetry: onRetry,
    ),
  );
}

class _ConnectivityFrame extends StatelessWidget {
  const new({
    required this.onCreate,
    required this.onResume,
    required this.onClosed,
    required this.onRetry,
  });

  final VoidCallback onCreate;
  final VoidCallback? onResume;
  final VoidCallback onClosed;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    final copy = _surplusEmptyCopy(context);
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(PanganKitaSpacing.md),
          sliver: SliverList.list(
            children: [
              Text(
                copy.uiDemoStoreMedan,
                style: const TextStyle(color: _muted),
              ),
              const SizedBox(height: PanganKitaSpacing.md),
              if (retry != null)
                _OfflineBanner(onRetry: retry)
              else
                Text(
                  copy.uiDemoDate,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              const SizedBox(height: PanganKitaSpacing.sm),
              _EmptyPreviewTabs(onResume: onResume, onClosed: onClosed),
              const Divider(height: 1, color: PanganKitaColors.borderNeutral),
              const SizedBox(height: PanganKitaSpacing.sm),
              if (retry == null)
                const _LoadingListings()
              else
                const _SurplusOfflinePanel(),
            ],
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: _ConnectivityFooter(
              offline: retry != null,
              onCreate: onCreate,
              onResume: onResume,
            ),
          ),
        ),
      ],
    );
  }
}

class _ConnectivityFooter extends StatelessWidget {
  const new({
    required this.offline,
    required this.onCreate,
    required this.onResume,
  });

  final bool offline;
  final VoidCallback onCreate;
  final VoidCallback? onResume;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    return Padding(
      padding: const EdgeInsets.all(PanganKitaSpacing.md),
      child: offline
          ? _OfflineDraftActions(onCreate: onCreate, onResume: onResume)
          : SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: Text(copy.merchantEmptyAdd, textAlign: TextAlign.center),
              ),
            ),
    );
  }
}

class _LoadingListings extends StatelessWidget {
  const new();

  static const _progress = 0.68;
  static const _placeholderRows = 3;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusEmptyCopy(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: PanganKitaSpacing.sm,
      children: [
        const ExcludeSemantics(
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: PanganKitaColors.borderNeutral,
            color: _green,
            minHeight: 4,
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
        Semantics(
          liveRegion: true,
          child: Text(
            copy.merchantConnectivityLoadingLabel,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        ExcludeSemantics(
          child: Column(
            children: List.filled(_placeholderRows, const _SkeletonOfferRow()),
          ),
        ),
      ],
    );
  }
}

class _SkeletonOfferRow extends StatelessWidget {
  const new();

  static const _photoSize = 76.0;
  static const _nameWidth = 186.0;
  static const _lineWidth = 118.0;
  static const _pillWidth = 66.0;
  static const _shiftedPillWidth = 56.0;

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      Row(
        children: [
          SizedBox.square(
            dimension: _photoSize,
            child: DecoratedBox(decoration: _skeletonDecoration),
          ),
          SizedBox(width: PanganKitaSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PanganKitaSpacing.sm,
              children: [
                _SkeletonBar(width: _nameWidth, height: 16),
                _SkeletonBar(width: _lineWidth, height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SkeletonBar(width: _pillWidth, height: 14),
                    _SkeletonBar(width: _shiftedPillWidth, height: 12),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      Divider(color: PanganKitaColors.borderNeutral),
    ],
  );
}

class _SkeletonBar extends StatelessWidget {
  const new({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) =>
      Container(width: width, height: height, decoration: _skeletonDecoration);
}

const _skeletonDecoration = BoxDecoration(
  color: PanganKitaColors.borderNeutral,
  borderRadius: BorderRadius.all(Radius.circular(PanganKitaRadii.control)),
);
