part of 'order_report_status_page.dart';

const _detailInlineWidth = 250.0;
const _detailReferenceFontSize = 14.0;
const _detailLabelWeight = 2;
const _detailValueWeight = 3;

class _ReportClosed extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _ExampleReportIdentity(),
        const SizedBox(height: _space),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Chip(
            avatar: const Icon(Icons.check, color: _green),
            label: Text(strings.reportStatusClosedSample),
            backgroundColor: PanganKitaColors.positiveSurface,
            side: BorderSide.none,
            shape: const StadiumBorder(),
          ),
        ),
        _OutcomeHeading(title: strings.reportStatusRefundOutcome),
        const SizedBox(height: _space),
        Row(
          children: [
            const Icon(Icons.person_outline, color: _green),
            const SizedBox(width: _space),
            Expanded(child: Text(strings.reportStatusSampleConfirmation)),
          ],
        ),
        const SizedBox(height: _gutter),
        const _ExampleRefundDetails(),
        const SizedBox(height: _space),
        const _ReportCard(
          child: _ReportTimeline(
            stages: [_ReportStage.exampleApproval, _ReportStage.exampleDone],
          ),
        ),
        const SizedBox(height: _gutter),
        const _ReportClosedActions(),
      ],
    );
  }
}

class _ExampleRefundDetails extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    return _ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RefundDetailRow(
            label: strings.reportStatusAmount,
            value: strings.reportStatusSampleAmount,
            emphasized: true,
          ),
          const Divider(color: PanganKitaColors.borderNeutral),
          _RefundDetailRow(
            label: strings.reportStatusMethod,
            value: strings.reportStatusSampleMethod,
          ),
          const Divider(color: PanganKitaColors.borderNeutral),
          _RefundDetailRow(
            label: strings.reportStatusConfirmed,
            value: strings.reportStatusSampleDoneAt,
          ),
        ],
      ),
    );
  }
}

class _RefundDetailRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final caption = Text(label, style: const TextStyle(color: _muted));
      final detail = Text(
        value,
        style: emphasized
            ? Theme.of(context).textTheme.titleMedium?.copyWith(color: _green)
            : null,
      );
      if (constraints.maxWidth < _minimumInlineDetailWidth(context)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            caption,
            const SizedBox(height: PanganKitaSpacing.xs),
            detail,
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: _detailLabelWeight, child: caption),
          const SizedBox(width: _space),
          Expanded(flex: _detailValueWeight, child: detail),
        ],
      );
    },
  );

  double _minimumInlineDetailWidth(BuildContext context) =>
      _detailInlineWidth *
      MediaQuery.textScalerOf(context).scale(_detailReferenceFontSize) /
      _detailReferenceFontSize;
}

class _ReportClosedActions extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.reportStatusNoRefund,
          style: const TextStyle(color: _muted),
        ),
        const SizedBox(height: _gutter),
        FilledButton.icon(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context, true).ignore(),
          label: Text(strings.reportStatusBackToOrder),
        ),
        TextButton(
          onPressed: () => DemoNotice.show(context, _helpUnavailable),
          child: Text(strings.reportStatusStillAnIssue),
        ),
      ],
    );
  }
}
