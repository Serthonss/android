import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

part 'report_closed.dart';
part 'report_needs_information.dart';
part 'report_timeline.dart';

const double _gutter = PanganKitaSpacing.md;
const double _section = PanganKitaSpacing.lg;
const double _space = PanganKitaSpacing.sm;
const Color _ink = PanganKitaColors.inkDeep;
const Color _muted = PanganKitaColors.textSecondaryCool;
const Color _green = PanganKitaColors.brandPrimaryStrong;
const _attachmentIconSize = 72.0;
const _cannotSendReportInformation =
    'Informasi dan foto tidak dapat dikirim dalam pratinjau offline.';
const _helpUnavailable =
    'Bantuan langsung tidak terhubung dalam pratinjau offline.';

/// A customer's illustrative report status, separate from merchant results.
///
/// Every entry is fixed sample data. No report, upload, refund or message is
/// submitted, and the example is not linked to the order that opened it.
class OrderReportStatusPage extends StatefulWidget {
  /// Creates the read-only report status examples.
  ///
  /// The route returns true when the customer explicitly chooses to close help
  /// and go back to the preview order, or null on ordinary back navigation.
  const new({super.key});

  @override
  State<OrderReportStatusPage> createState() => _OrderReportStatusPageState();
}

enum _ReportView { review, moreInfo, closed }

class _OrderReportStatusPageState extends State<OrderReportStatusPage> {
  _ReportView _view = _ReportView.review;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ListView(
        key: ValueKey(_view),
        padding: const EdgeInsets.only(bottom: _section),
        children: [
          _ReportHeader(
            view: _view,
            onSelected: (view) => setState(() => _view = view),
          ),
          const Divider(color: PanganKitaColors.borderNeutral, height: 1),
          Padding(
            padding: const EdgeInsets.all(_gutter),
            child: switch (_view) {
              _ReportView.review => _ReviewContent(
                onPreview: () => _showExampleAttachment(context),
              ),
              _ReportView.moreInfo => const _ReportNeedsInformation(),
              _ReportView.closed => const _ReportClosed(),
            },
          ),
        ],
      ),
    ),
  );

  void _showExampleAttachment(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const I18nText('Lampiran contoh'),
        content: const SingleChildScrollView(child: _AttachmentIllustration()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const I18nText('Tutup'),
          ),
        ],
      ),
    ).ignore();
  }
}

class _ReviewContent extends StatelessWidget {
  const new({required this.onPreview});

  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _ReviewSummary(),
      const SizedBox(height: _section),
      const _ReportTimeline(),
      const SizedBox(height: _section),
      _RequestSummary(onPreview: onPreview),
      const SizedBox(height: _section),
      const _ReportActions(),
    ],
  );
}

class _ReportHeader extends StatelessWidget {
  const new({required this.view, required this.onSelected});

  final _ReportView view;
  final ValueChanged<_ReportView> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: _gutter, horizontal: _space),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BackButton(color: _ink),
        const SizedBox(width: _space),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: I18nText(
                  'Status laporan',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
                ),
              ),
              if (view == _ReportView.review) const _ExampleReportIdentity(),
            ],
          ),
        ),
        _ReportPreviewMenu(view: view, onSelected: onSelected),
      ],
    ),
  );
}

class _ExampleReportIdentity extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      I18nText(
        '#LP-DEMO-0241 · Pesanan #PK-DEMO-1042',
        style: TextStyle(color: _muted),
      ),
      SizedBox(height: PanganKitaSpacing.xs),
      I18nText(
        'Pratinjau offline · bukan laporan nyata',
        style: TextStyle(color: _green),
      ),
    ],
  );
}

AppLocalizations _reportStrings(BuildContext context) =>
    context.i18n ?? lookupAppLocalizations(const Locale('id'));

class _ReportPreviewMenu extends StatelessWidget {
  const new({required this.view, required this.onSelected});

  final _ReportView view;
  final ValueChanged<_ReportView> onSelected;

  @override
  Widget build(BuildContext context) {
    final strings = _reportStrings(context);
    return PopupMenuButton<_ReportView>(
      tooltip: strings.reportStatusPreviewOptions,
      initialValue: view,
      onSelected: onSelected,
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _ReportView.review,
          child: I18nText('Sedang ditinjau'),
        ),
        PopupMenuItem(
          value: _ReportView.moreInfo,
          child: Text(strings.reportStatusNeedsInfo),
        ),
        PopupMenuItem(
          value: _ReportView.closed,
          child: Text(strings.reportStatusClosed),
        ),
      ],
    );
  }
}

class _ReviewSummary extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => _ReportCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.find_in_page_outlined, color: _green, size: 32),
        const SizedBox(width: _gutter),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: I18nText(
                  'Sedang ditinjau',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: _green, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: PanganKitaSpacing.xs),
              const I18nText(
                'Contoh saat laporan diterima dan sedang diproses.',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _RequestSummary extends StatelessWidget {
  const new({required this.onPreview});

  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: I18nText(
          'Permintaan contoh',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: _ink),
        ),
      ),
      const SizedBox(height: _space),
      _ReportCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            I18nText(
              'Pengembalian dana · Rp30.000',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: _ink),
            ),
            const SizedBox(height: _space),
            const _PendingDecisionBadge(),
            const Divider(color: PanganKitaColors.borderNeutral),
            Row(
              children: [
                const Icon(Icons.attach_file, color: _ink),
                const SizedBox(width: _space),
                const Expanded(child: I18nText('1 lampiran contoh')),
                TextButton(
                  onPressed: onPreview,
                  child: const I18nText('Lihat'),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _PendingDecisionBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Chip(
    label: I18nText(
      'Belum diputuskan',
      style: TextStyle(
        color: PanganKitaColors.attentionText,
        fontWeight: FontWeight.w700,
      ),
    ),
    avatar: Icon(Icons.hourglass_bottom, color: PanganKitaColors.attentionText),
    backgroundColor: PanganKitaColors.urgencySurface,
    shape: StadiumBorder(),
    side: BorderSide.none,
  );
}

class _ReportActions extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const I18nText(
        'Ada informasi tambahan?',
        style: TextStyle(color: _muted),
      ),
      const SizedBox(height: _space),
      OutlinedButton.icon(
        icon: const Icon(Icons.chat_bubble_outline),
        onPressed: () => DemoNotice.show(context, _cannotSendReportInformation),
        label: const I18nText('Tambahkan informasi'),
      ),
      const SizedBox(height: _space),
      TextButton(
        onPressed: () => DemoNotice.show(context, _helpUnavailable),
        child: const I18nText('Hubungi bantuan'),
      ),
    ],
  );
}

class _AttachmentIllustration extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Center(
        child: Icon(
          Icons.bakery_dining_outlined,
          size: _attachmentIconSize,
          color: _green,
        ),
      ),
      SizedBox(height: _space),
      I18nText('Hanya ilustrasi. Tidak ada foto yang diunggah.'),
    ],
  );
}

class _ReportCard extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(_gutter), child: child),
  );
}
