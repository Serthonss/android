part of 'surplus_page.dart';

const double _failureGutter = PanganKitaSpacing.md;
const double _failureGap = PanganKitaSpacing.sm;

class _SurplusLoadFailurePreview extends StatefulWidget {
  const new({required this.onRetry, required this.onClosed});

  final VoidCallback onRetry;
  final VoidCallback onClosed;

  @override
  State<_SurplusLoadFailurePreview> createState() =>
      _SurplusLoadFailurePreviewState();
}

class _SurplusLoadFailurePreviewState
    extends State<_SurplusLoadFailurePreview> {
  _SurplusFailureFeedback? _feedback;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusPreviewCopy(context);

    return ListView(
      padding: const EdgeInsets.all(_failureGutter),
      children: [
        Text(copy.uiDemoStoreMedan, style: const TextStyle(color: _muted)),
        const SizedBox(height: _failureGutter),
        Text(copy.uiDemoDate, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: _failureGutter),
        _SurplusFailureTabs(onDraft: _showNoDraft, onClosed: widget.onClosed),
        const Divider(height: 1),
        const SizedBox(height: PanganKitaSpacing.lg),
        _SurplusFailurePanel(
          onRetry: widget.onRetry,
          onDraft: _showNoDraft,
          onSupport: _showSupportUnavailable,
          message: _feedback?.label(copy),
        ),
      ],
    );
  }

  void _showNoDraft() =>
      setState(() => _feedback = _SurplusFailureFeedback.noDraft);

  void _showSupportUnavailable() =>
      setState(() => _feedback = _SurplusFailureFeedback.noSupport);
}

enum _SurplusFailureFeedback {
  noDraft,
  noSupport;

  String label(AppLocalizations copy) => switch (this) {
    noDraft => copy.merchantFailureNoDraft,
    noSupport => copy.merchantFailureNoSupport,
  };
}

class _SurplusFailureTabs extends StatelessWidget {
  const new({required this.onDraft, required this.onClosed});

  final VoidCallback onDraft;
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusPreviewCopy(context);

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
                padding: const EdgeInsets.symmetric(vertical: _failureGap),
                child: Text(
                  copy.merchantFailureTabActive,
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
            onPressed: onDraft,
            child: Text(
              copy.merchantFailureTabDraft,
              textAlign: TextAlign.center,
            ),
          ),
        ),
        Expanded(
          child: TextButton(
            onPressed: onClosed,
            child: Text(
              copy.merchantFailureTabClosed,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}

class _SurplusFailurePanel extends StatelessWidget {
  const new({
    required this.onRetry,
    required this.onDraft,
    required this.onSupport,
    required this.message,
  });

  static const _illustrationRadius = 43.0;
  static const _illustrationSize = 46.0;

  final VoidCallback onRetry;
  final VoidCallback onDraft;
  final VoidCallback onSupport;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusPreviewCopy(context);
    final feedback = message;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(
          child: CircleAvatar(
            radius: _illustrationRadius,
            backgroundColor: PanganKitaColors.informationSurface,
            child: Icon(
              Icons.cloud_off_outlined,
              size: _illustrationSize,
              color: _ink,
            ),
          ),
        ),
        const SizedBox(height: _failureGutter),
        Semantics(
          header: true,
          child: Text(
            copy.merchantFailureTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: _green),
          ),
        ),
        const SizedBox(height: _failureGap),
        Text(
          copy.merchantFailureDescription,
          textAlign: TextAlign.center,
          style: const TextStyle(color: _muted),
        ),
        const SizedBox(height: _failureGutter),
        _SurplusFailureActions(
          onRetry: onRetry,
          onDraft: onDraft,
          onSupport: onSupport,
        ),
        if (feedback != null)
          Semantics(
            liveRegion: true,
            child: Text(feedback, textAlign: TextAlign.center),
          ),
      ],
    );
  }
}

class _SurplusFailureActions extends StatelessWidget {
  const new({
    required this.onRetry,
    required this.onDraft,
    required this.onSupport,
  });

  final VoidCallback onRetry;
  final VoidCallback onDraft;
  final VoidCallback onSupport;

  @override
  Widget build(BuildContext context) {
    final copy = _surplusPreviewCopy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _failureGap,
      children: [
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: Text(copy.merchantFailureRetry, textAlign: TextAlign.center),
        ),
        OutlinedButton(
          onPressed: onDraft,
          child: Text(
            copy.merchantFailureOpenDraft,
            textAlign: TextAlign.center,
          ),
        ),
        TextButton(
          onPressed: onSupport,
          child: Text(copy.merchantFailureSupport, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
