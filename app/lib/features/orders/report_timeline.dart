part of 'order_report_status_page.dart';

const _markerSize = 26.0;
const _connectorWidth = 2.0;

class _ReportTimeline extends StatelessWidget {
  const new({
    this.stages = const [
      _ReportStage.received,
      _ReportStage.review,
      _ReportStage.decision,
    ],
  });

  final List<_ReportStage> stages;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < stages.length; i++)
        _ReportStep(stage: stages[i], isLast: i == stages.length - 1),
    ],
  );
}

class _ReportStep extends StatelessWidget {
  const new({required this.stage, required this.isLast});

  final _ReportStage stage;
  final bool isLast;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (!isLast)
        PositionedDirectional(
          start: (_markerSize - _connectorWidth) / 2,
          top: _markerSize + PanganKitaSpacing.xs,
          bottom: PanganKitaSpacing.xs,
          width: _connectorWidth,
          child: ColoredBox(
            color: stage.icon == Icons.check_circle
                ? _green
                : PanganKitaColors.borderNeutral,
          ),
        ),
      Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : _gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              stage.icon,
              size: _markerSize,
              color: stage == _ReportStage.decision ? _muted : _green,
            ),
            const SizedBox(width: _gutter),
            Expanded(child: _ReportStepText(stage: stage)),
          ],
        ),
      ),
    ],
  );
}

class _ReportStepText extends StatelessWidget {
  const new({required this.stage});

  final _ReportStage stage;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        stage.title(context),
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(color: stage == _ReportStage.decision ? _muted : _ink),
      ),
      Text(stage.detail(context), style: const TextStyle(color: _muted)),
      if (stage == _ReportStage.review) ...[
        const SizedBox(height: PanganKitaSpacing.xs),
        const I18nText('Dalam contoh ini, rincian diperiksa bersama toko.'),
      ],
    ],
  );
}

enum _ReportStage {
  received(Icons.check_circle),
  review(Icons.radio_button_checked),
  decision(Icons.radio_button_unchecked),
  exampleReceived(Icons.check_circle),
  exampleRequest(Icons.radio_button_checked),
  exampleApproval(Icons.check_circle),
  exampleDone(Icons.check_circle);

  new(this.icon);

  final IconData icon;

  String title(BuildContext context) => switch (this) {
    received ||
    exampleReceived => translateDisplayText(context, 'Laporan diterima'),
    review => translateDisplayText(context, 'Bukti sedang diperiksa'),
    decision => translateDisplayText(context, 'Keputusan laporan'),
    exampleRequest => _reportStrings(context).reportStatusInfoRequested,
    exampleApproval => _reportStrings(context).reportStatusStoreApproved,
    exampleDone => _reportStrings(context).reportStatusReceiptConfirmed,
  };

  String detail(BuildContext context) => switch (this) {
    received => translateDisplayText(context, '14 Des · 19.32 WIB'),
    review => translateDisplayText(context, '14 Des · 19.40 WIB'),
    decision => translateDisplayText(
      context,
      'Belum ada keputusan dalam contoh ini.',
    ),
    exampleReceived => _reportStrings(context).reportStatusSampleReceivedAt,
    exampleRequest => _reportStrings(context).reportStatusSampleRequestedAt,
    exampleApproval => _reportStrings(context).reportStatusSampleApprovalAt,
    exampleDone => _reportStrings(context).reportStatusSampleDoneAt,
  };
}
