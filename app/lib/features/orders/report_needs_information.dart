part of 'order_report_status_page.dart';

const _outcomeIconSize = 32.0;

class _ReportNeedsInformation extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _ExampleReportIdentity(),
        const SizedBox(height: _gutter),
        _OutcomeHeading(
          title: strings.reportStatusNeedsInfo,
          icon: Icons.find_in_page_outlined,
        ),
        const SizedBox(height: _gutter),
        const _ExamplePhotoRequest(),
        const SizedBox(height: _space),
        Text(
          strings.reportStatusReplyHint,
          style: const TextStyle(color: _muted),
        ),
        const SizedBox(height: _gutter),
        const _ReportCard(
          child: _ReportTimeline(
            stages: [_ReportStage.exampleReceived, _ReportStage.exampleRequest],
          ),
        ),
        const SizedBox(height: _space),
        const _ExamplePendingRequest(),
        const SizedBox(height: _gutter),
        const _ExtraInformationActions(),
      ],
    );
  }
}

class _ExamplePhotoRequest extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    const attention = PanganKitaColors.attentionText;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: PanganKitaColors.urgencySurface,
        borderRadius: BorderRadius.all(Radius.circular(PanganKitaRadii.card)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_gutter),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: PanganKitaColors.surfaceWarm,
              foregroundColor: attention,
              child: Icon(Icons.attach_file),
            ),
            const SizedBox(width: _space),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.reportStatusPhotoNeeded,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: attention),
                  ),
                  Text(
                    strings.reportStatusPhotoRequest,
                    style: const TextStyle(color: attention),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamplePendingRequest extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    return _ReportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.reportStatusSampleRequest,
            style: const TextStyle(color: _muted),
          ),
          I18nText(
            'Pengembalian dana · Rp30.000',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: _ink),
          ),
          const SizedBox(height: PanganKitaSpacing.xs),
          const _PendingDecisionBadge(),
        ],
      ),
    );
  }
}

class _ExtraInformationActions extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.add_photo_alternate_outlined),
          onPressed: () => _showOfflineNotice(context),
          label: const I18nText('Tambahkan informasi'),
        ),
        const SizedBox(height: _space),
        OutlinedButton.icon(
          icon: const Icon(Icons.chat_bubble_outline),
          onPressed: () => _showOfflineNotice(context),
          label: Text(strings.reportStatusReplyWithoutPhoto),
        ),
      ],
    );
  }

  void _showOfflineNotice(BuildContext context) =>
      DemoNotice.show(context, _cannotSendReportInformation);
}

class _OutcomeHeading extends StatelessWidget {
  const new({required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (icon case final symbol?) ...[
        Icon(symbol, color: _green, size: _outcomeIconSize),
        const SizedBox(width: _gutter),
      ],
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineLarge
                ?.copyWith(color: _green, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ],
  );
}
