import 'package:flutter/material.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_copy_draft.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/format_rupiah.dart';

part 'merchant_offer_copy_draft_fields.dart';

const double _gutter = PanganKitaSpacing.md;
const double _gap = PanganKitaSpacing.sm;
const Color _green = PanganKitaColors.brandPrimaryStrong;
const Color _ink = PanganKitaColors.inkDeep;
const Color _muted = PanganKitaColors.textSecondaryCool;
const _dateYearWindow = 2;

/// A local copy of the closed merchant example; it cannot publish an offer.
class MerchantOfferCopyDraftPage extends StatefulWidget {
  /// Uses a draft owned by the open Surplus route when [session] is supplied.
  const new({this.session, super.key});

  /// In-memory saved inputs only; no listing, stock, or server is changed.
  final ValueNotifier<MerchantOfferCopyDraft?>? session;

  @override
  State<MerchantOfferCopyDraftPage> createState() =>
      _MerchantOfferCopyDraftPageState();
}

class _MerchantOfferCopyDraftPageState
    extends State<MerchantOfferCopyDraftPage> {
  late final _quantity = TextEditingController(
    text: widget.session?.value?.quantity,
  );
  late final Map<MerchantCopyDay, DateTime> _days = {
    ...?widget.session?.value?.days,
  };
  late final Map<MerchantCopyClock, TimeOfDay> _clocks = {
    ...?widget.session?.value?.clocks,
  };
  bool _showBanner = true;
  String? _feedback;

  MerchantOfferCopyDraft get _current => MerchantOfferCopyDraft(
    quantity: _quantity.text,
    days: _days,
    clocks: _clocks,
  );

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          const _CopyHeader(),
          const Divider(height: 1, color: PanganKitaColors.borderNeutral),
          Expanded(
            child: _MerchantOfferCopyDraftFields(
              introduction: _CopyIntroduction(
                onDismiss: _showBanner ? _dismissBanner : null,
                copiedFromExample: widget.session != null,
              ),
              batch: _CopyBatchFields(
                quantity: _quantity,
                draft: _current,
                onDay: _pickDay,
                onClock: _pickClock,
                onQuantity: _quantityChanged,
              ),
              actions: _CopyActions(
                feedback: _feedback,
                onPublish: _previewPublish,
                onSave: widget.session == null ? null : _save,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  void _dismissBanner() => setState(() => _showBanner = false);

  void _quantityChanged(String _) {
    if (_feedback != null) setState(() => _feedback = null);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    widget.session?.value = MerchantOfferCopyDraft(
      quantity: _quantity.text,
      days: Map.unmodifiable(_days),
      clocks: Map.unmodifiable(_clocks),
    );
    setState(() => _feedback = _copy(context).merchantCopySaved);
  }

  void _previewPublish() {
    FocusScope.of(context).unfocus();
    final copy = _copy(context);
    final feedback = switch (_current.issue) {
      MerchantCopyIssue.incomplete => copy.merchantCopyIncomplete,
      MerchantCopyIssue.limit => copy.merchantCopyLimitOrder,
      MerchantCopyIssue.pickupOrder => copy.merchantCopyPickupOrder,
      MerchantCopyIssue.pickupBounds => copy.merchantCopyPickupBounds,
      null => copy.merchantCopyUnavailable,
    };
    setState(() => _feedback = feedback);
  }

  Future<void> _pickDay(MerchantCopyDay field) async {
    FocusScope.of(context).unfocus();
    final initial = _days[field] ?? DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - _dateYearWindow),
      lastDate: DateTime(initial.year + _dateYearWindow),
      helpText: field.label(_copy(context)),
    );
    if (!mounted || day == null) return;
    setState(() {
      _days[field] = day;
      _feedback = null;
    });
  }

  Future<void> _pickClock(MerchantCopyClock field) async {
    FocusScope.of(context).unfocus();
    final time = await showTimePicker(
      context: context,
      initialTime: _clocks[field] ?? TimeOfDay.now(),
      helpText: field.label(_copy(context)),
    );
    if (!mounted || time == null) return;
    setState(() {
      _clocks[field] = time;
      _feedback = null;
    });
  }
}

class _CopyHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _gap),
      child: Row(
        children: [
          const BackButton(color: _ink),
          Expanded(
            child: Wrap(
              spacing: _gap,
              runSpacing: PanganKitaSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _CopyHeading(copy.merchantCopyTitle),
                DecoratedBox(
                  decoration: const ShapeDecoration(
                    color: PanganKitaColors.positiveSurfaceMuted,
                    shape: StadiumBorder(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _gap,
                      vertical: PanganKitaSpacing.xs,
                    ),
                    child: Text(copy.merchantCopyUnpublished),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CopyActions extends StatelessWidget {
  const new({
    required this.feedback,
    required this.onPublish,
    required this.onSave,
  });

  final String? feedback;
  final VoidCallback onPublish;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);
    final message = feedback;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (message != null) ...[
          Semantics(liveRegion: true, child: Text(message)),
          const SizedBox(height: _gap),
        ],
        FilledButton(
          onPressed: onPublish,
          child: Text(copy.merchantCopyPublish, textAlign: TextAlign.center),
        ),
        const SizedBox(height: _gap),
        OutlinedButton(
          onPressed: onSave,
          child: Text(copy.merchantCopySave, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class _CopyHeading extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      label,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: _ink),
    ),
  );
}

AppLocalizations _copy(BuildContext context) =>
    context.i18n ?? lookupAppLocalizations(const Locale('id'));

extension on MerchantCopyDay {
  String label(AppLocalizations copy) => switch (this) {
    MerchantCopyDay.prepared => copy.merchantCopyPreparedDate,
    MerchantCopyDay.limit => copy.merchantCopyLimitDate,
  };
}

extension on MerchantCopyClock {
  String label(AppLocalizations copy) => switch (this) {
    MerchantCopyClock.prepared => copy.merchantCopyPreparedTime,
    MerchantCopyClock.limit => copy.merchantCopyLimitTime,
    MerchantCopyClock.pickupStart => copy.merchantCopyPickupStart,
    MerchantCopyClock.pickupEnd => copy.merchantCopyPickupEnd,
  };
}
