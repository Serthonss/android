import 'package:flutter/material.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_example.dart';
import 'package:pangankita/i18n/generated/app_localizations.dart';
import 'package:pangankita/shared/format_rupiah.dart';

part 'merchant_offer_management_sections.dart';
part 'merchant_offer_management_details.dart';

/// Displays an illustrative merchant offer without modifying any listings.
class MerchantOfferManagementPage extends StatefulWidget {
  /// Opens the selected [example]; preferences disappear when the page closes.
  ///
  /// A missing example displays a recoverable message, not a fabricated offer.
  const new({required this.example, super.key});

  /// The local example selected in Surplus, or null for an invalid route.
  final MerchantOfferExample? example;

  @override
  State<MerchantOfferManagementPage> createState() =>
      _MerchantOfferManagementPageState();
}

class _MerchantOfferManagementPageState
    extends State<MerchantOfferManagementPage> {
  bool _paused = false;
  bool _noticeVisible = true;

  void _setPaused({required bool paused}) => setState(() {
    _paused = paused;
    _noticeVisible = true;
  });

  Future<void> _confirmPause() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _PauseConfirmation(),
    );
    if (mounted && confirmed == true) _setPaused(paused: true);
  }

  @override
  Widget build(BuildContext context) {
    final labels = context._offerLabels;
    final example = widget.example;
    final togglePaused = _paused
        ? () => _setPaused(paused: false)
        : _confirmPause;
    return Scaffold(
      backgroundColor: PanganKitaColors.surfaceWarm,
      appBar: AppBar(title: Text(labels.merchantManageTitle)),
      body: SafeArea(
        child: example == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(PanganKitaSpacing.md),
                  child: Text(labels.merchantManageUnavailable),
                ),
              )
            : _MerchantOfferManagementSections(
                example: example,
                paused: _paused,
                noticeVisible: _noticeVisible,
                onDismiss: () => setState(() => _noticeVisible = false),
                onToggle: togglePaused,
              ),
      ),
    );
  }
}

extension on BuildContext {
  AppLocalizations get _offerLabels =>
      AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('id'));
}
