part of 'order_report_preview_page.dart';

class _ReportSimulationFooter extends StatelessWidget {
  const new({
    required this.simulation,
    required this.onPrimary,
    required this.onDraft,
  });

  final _ReportSimulation simulation;
  final VoidCallback onPrimary;
  final VoidCallback onDraft;

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (simulation == _ReportSimulation.none)
          Text(labels.orderReportResolutionNote)
        else
          Semantics(liveRegion: true, child: Text(_hint(labels))),
        const SizedBox(height: _gutter),
        if (simulation == _ReportSimulation.sending)
          const _ReportSimulatedProgress()
        else
          FilledButton(
            onPressed: onPrimary,
            child: Text(_action(labels), textAlign: TextAlign.center),
          ),
        if (simulation == _ReportSimulation.sendFailed ||
            simulation == _ReportSimulation.attachmentFailed) ...[
          const SizedBox(height: _gap),
          OutlinedButton(
            onPressed: onDraft,
            child: Text(
              labels.orderReportDemoKeepDraft,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  String _hint(AppLocalizations labels) => switch (simulation) {
    _ReportSimulation.sending => labels.orderReportDemoProgressHint,
    _ReportSimulation.sendFailed => labels.orderReportDemoRetryHint,
    _ => labels.orderReportResolutionNote,
  };

  String _action(AppLocalizations labels) => switch (simulation) {
    _ReportSimulation.none => labels.orderReportCheck,
    _ReportSimulation.sendFailed => labels.orderReportDemoRetrySend,
    _ReportSimulation.attachmentFailed =>
      labels.orderReportDemoSendWithoutPhoto,
    _ => labels.orderReportDemoStart,
  };
}

class _ReportSimulatedProgress extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: null,
    style: FilledButton.styleFrom(
      disabledBackgroundColor: PanganKitaColors.brandPrimaryStrong,
      disabledForegroundColor: Colors.white,
    ),
    icon: ExcludeSemantics(
      child: SizedBox.square(
        dimension: _reportProgressSize,
        child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: _reportProgressStroke,
          value: MediaQuery.disableAnimationsOf(context)
              ? _reportStillProgress
              : null,
        ),
      ),
    ),
    label: Text(
      _labels(context).orderReportDemoSending,
      textAlign: TextAlign.center,
    ),
  );
}

const _warningTintOpacity = 0.12;
const _warningTextOpacity = 0.62;

const _reportProgressSize = 20.0;
const _reportProgressStroke = 2.0;
const _reportStillProgress = 0.68;

class _ReportSendFailure extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    final background = Color.alphaBlend(
      PanganKitaColors.danger.withValues(alpha: _warningTintOpacity),
      PanganKitaColors.surfaceWarm,
    );
    final emphasis = Color.alphaBlend(
      PanganKitaColors.danger.withValues(alpha: _warningTextOpacity),
      PanganKitaColors.inkDeep,
    );
    return Semantics(
      liveRegion: true,
      child: Card(
        color: background,
        margin: const EdgeInsets.only(bottom: _gap),
        child: Padding(
          padding: const EdgeInsets.all(_gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, color: emphasis),
              const SizedBox(width: _gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      labels.orderReportDemoSendFailed,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(color: emphasis),
                    ),
                    Text(
                      labels.orderReportDemoFailureRetains,
                      style: const TextStyle(color: PanganKitaColors.inkDeep),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportDemoMenu extends StatelessWidget {
  const new({required this.enabled, required this.onSelected});

  final bool enabled;
  final ValueChanged<_ReportDemoChoice> onSelected;

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    return PopupMenuButton<_ReportDemoChoice>(
      enabled: enabled,
      tooltip: labels.orderReportDemoOptions,
      onSelected: onSelected,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _ReportDemoChoice.normal,
          child: Text(labels.orderReportDemoNormal),
        ),
        PopupMenuItem(
          value: _ReportDemoChoice.send,
          child: Text(labels.orderReportDemoSendOption),
        ),
        PopupMenuItem(
          value: _ReportDemoChoice.attachment,
          child: Text(labels.orderReportDemoPhotoOption),
        ),
      ],
    );
  }
}
