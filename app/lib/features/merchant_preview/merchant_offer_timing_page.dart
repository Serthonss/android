import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_ingredients_draft.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_timing_draft.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

part 'merchant_offer_timing_fields.dart';

const double _gap = PanganKitaSpacing.sm;
const double _gutter = PanganKitaSpacing.md;
const Color _ink = PanganKitaColors.inkDeep;
const Color _green = PanganKitaColors.brandPrimaryStrong;
const Color _muted = PanganKitaColors.textSecondaryCool;
const _wideFields = 344.0;
const _wideHeader = 350.0;
const _largerText = 1.25;
const _controlHeight = 48.0;
const _dateYearWindow = 2;

/// The second step of the merchant's offline offer demonstration.
class MerchantOfferTimingPage extends StatefulWidget {
  /// Uses drafts owned by the open Editor route, when provided.
  const new({this.draft, this.ingredientsDraft, super.key});

  /// Optional in-memory draft; saving never writes to the device or server.
  final ValueNotifier<MerchantOfferTimingDraft?>? draft;

  /// Optional ingredient draft forwarded to the following preview step.
  final ValueNotifier<MerchantOfferIngredientsDraft?>? ingredientsDraft;

  @override
  State<MerchantOfferTimingPage> createState() =>
      _MerchantOfferTimingPageState();
}

class _MerchantOfferTimingPageState extends State<MerchantOfferTimingPage> {
  late DateTime? _preparedDay = widget.draft?.value?.preparedDay;
  late TimeOfDay? _preparedTime = widget.draft?.value?.preparedTime;
  late DateTime? _limitDay = widget.draft?.value?.limitDay;
  late TimeOfDay? _limitTime = widget.draft?.value?.limitTime;
  late TimeOfDay? _pickupStart = widget.draft?.value?.pickupStart;
  late TimeOfDay? _pickupEnd = widget.draft?.value?.pickupEnd;
  late MerchantOfferStorageExample? _storage = widget.draft?.value?.storage;
  late final _storeNote = TextEditingController(
    text: widget.draft?.value?.storeNote,
  );
  late final _customerNote = TextEditingController(
    text: widget.draft?.value?.customerNote,
  );
  late bool _saved = widget.draft?.value != null;

  MerchantOfferTimingDraft get _current => MerchantOfferTimingDraft(
    preparedDay: _preparedDay,
    preparedTime: _preparedTime,
    limitDay: _limitDay,
    limitTime: _limitTime,
    pickupStart: _pickupStart,
    pickupEnd: _pickupEnd,
    storage: _storage,
    storeNote: _storeNote.text,
    customerNote: _customerNote.text,
  );

  @override
  void dispose() {
    _storeNote.dispose();
    _customerNote.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _TimingHeader(onSave: _save),
          const Divider(height: 1, color: PanganKitaColors.borderNeutral),
          Expanded(
            child: _MerchantOfferTimingFields(
              current: _current,
              onPick: _pick,
              onStorage: (value) => _edit(() => _storage = value),
              onNote: _markUnsaved,
              storeNote: _storeNote,
              customerNote: _customerNote,
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom == 0
        ? _TimingFooter(saved: _saved, onContinue: () => _continue().ignore())
        : null,
  );

  void _save() {
    FocusScope.of(context).unfocus();
    widget.draft?.value = _current;
    setState(() => _saved = true);
  }

  Future<void> _continue() async {
    final issue = _current.issue;
    if (issue == null) {
      _save();
      await Navigator.pushNamed<void>(
        context,
        AppRoutes.merchantOfferIngredientsPreview,
        arguments: widget.ingredientsDraft,
      );
      return;
    }
    FocusScope.of(context).unfocus();
    final labels = _copy(context);
    final message = switch (issue) {
      MerchantOfferTimingIssue.incomplete => labels.merchantTimingIncomplete,
      MerchantOfferTimingIssue.limitOrder => labels.merchantTimingLimitError,
      MerchantOfferTimingIssue.pickupOrder => labels.merchantTimingPickupError,
      MerchantOfferTimingIssue.pickupBounds => labels.merchantTimingBoundsError,
    };
    DemoNotice.show(context, message);
  }

  void _edit(VoidCallback update) => setState(() {
    update();
    _saved = false;
  });

  void _markUnsaved(String _) {
    if (_saved) setState(() => _saved = false);
  }

  Future<void> _pick(_TimingField field) => switch (field) {
    _TimingField.preparedDay || _TimingField.limitDay => _pickDate(field),
    _ => _pickTime(field),
  };

  Future<void> _pickDate(_TimingField field) async {
    final existing = field == _TimingField.preparedDay
        ? _preparedDay
        : _limitDay;
    final initial = existing ?? DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - _dateYearWindow),
      lastDate: DateTime(initial.year + _dateYearWindow),
      helpText: field.label(_copy(context)),
    );
    if (!mounted || selected == null) return;
    _edit(() {
      if (field == _TimingField.preparedDay) {
        _preparedDay = selected;
      } else {
        _limitDay = selected;
      }
    });
  }

  Future<void> _pickTime(_TimingField field) async {
    final existing = switch (field) {
      _TimingField.preparedTime => _preparedTime,
      _TimingField.limitTime => _limitTime,
      _TimingField.pickupStart => _pickupStart,
      _TimingField.pickupEnd => _pickupEnd,
      _ => null,
    };
    final selected = await showTimePicker(
      context: context,
      initialTime: existing ?? TimeOfDay.now(),
      helpText: field.label(_copy(context)),
    );
    if (!mounted || selected == null) return;
    _edit(() {
      switch (field) {
        case _TimingField.preparedTime:
          _preparedTime = selected;
        case _TimingField.limitTime:
          _limitTime = selected;
        case _TimingField.pickupStart:
          _pickupStart = selected;
        case _TimingField.pickupEnd:
          _pickupEnd = selected;
        case _TimingField.preparedDay || _TimingField.limitDay:
          break;
      }
    });
  }
}

enum _TimingField {
  preparedDay,
  preparedTime,
  limitDay,
  limitTime,
  pickupStart,
  pickupEnd;

  String label(AppLocalizations copy) => switch (this) {
    preparedDay => copy.merchantTimingPreparedDate,
    preparedTime => copy.merchantTimingPreparedTime,
    limitDay => copy.merchantTimingLimitDate,
    limitTime => copy.merchantTimingLimitTime,
    pickupStart => copy.merchantTimingPickupStart,
    pickupEnd => copy.merchantTimingPickupEnd,
  };
}

class _TimingHeader extends StatelessWidget {
  const new({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);
    final save = TextButton(
      onPressed: onSave,
      child: Text(copy.merchantOfferSaveDraft),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: _gap,
        vertical: PanganKitaSpacing.xs,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = _canPair(context, constraints, width: _wideHeader);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const BackButton(color: _ink),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _TimingHeading(copy.merchantTimingTitle),
                        _Note(copy.merchantOfferMerchant),
                      ],
                    ),
                  ),
                  if (wide) save,
                ],
              ),
              if (!wide) save,
            ],
          );
        },
      ),
    );
  }
}

class _TimingFooter extends StatelessWidget {
  const new({required this.saved, required this.onContinue});

  final bool saved;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _gutter)
            .copyWith(top: _gap, bottom: PanganKitaSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (saved) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  copy.merchantTimingSaved,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _green),
                ),
              ),
              const SizedBox(height: _gap),
            ],
            FilledButton(
              onPressed: onContinue,
              child: Text(copy.merchantTimingNext, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

AppLocalizations _copy(BuildContext context) =>
    context.i18n ?? lookupAppLocalizations(const Locale('id'));

bool _canPair(
  BuildContext context,
  BoxConstraints constraints, {
  required double width,
}) =>
    constraints.maxWidth >= width &&
    MediaQuery.textScalerOf(context).scale(1) <= _largerText;
