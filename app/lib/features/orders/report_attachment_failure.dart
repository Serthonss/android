part of 'order_report_preview_page.dart';

const _attachmentActionMinSize = Size(0, 48);

class _ReportAttachmentFailure extends StatelessWidget {
  const new({required this.onRetry, required this.onRemove});

  final VoidCallback onRetry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final labels = _labels(context);
    final actionStyle = OutlinedButton.styleFrom(
      minimumSize: _attachmentActionMinSize,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_gap),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _ReportAttachmentFailureHeading(),
            const SizedBox(height: _gap),
            Wrap(
              spacing: _gap,
              runSpacing: PanganKitaSpacing.xs,
              children: [
                OutlinedButton.icon(
                  onPressed: onRetry,
                  style: actionStyle,
                  icon: const Icon(Icons.refresh),
                  label: Text(labels.orderReportDemoRetryPhoto),
                ),
                Tooltip(
                  message: labels.orderReportRemovePhoto,
                  child: OutlinedButton.icon(
                    onPressed: onRemove,
                    style: actionStyle,
                    icon: const Icon(Icons.delete_outline),
                    label: Text(labels.orderReportDemoRemovePhoto),
                  ),
                ),
              ],
            ),
            const SizedBox(height: _gap),
            Text(labels.orderReportDemoNoPhotoHint),
          ],
        ),
      ),
    );
  }
}

class _ReportAttachmentFailureHeading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _ReportAttachmentSymbol(),
        const SizedBox(width: _gap),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              _labels(context).orderReportDemoPhotoFailed,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReportAttachmentSymbol extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          PanganKitaColors.danger.withValues(alpha: _warningTintOpacity),
          PanganKitaColors.surfaceWarm,
        ),
        border: Border.all(color: colors.error),
        borderRadius: const BorderRadius.all(
          Radius.circular(PanganKitaRadii.control),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_gap),
        child: Icon(Icons.broken_image_outlined, color: colors.error),
      ),
    );
  }
}
