import 'package:flutter/material.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_store_setup_draft.dart';
import 'package:pangankita/i18n/i18n.dart';
import 'package:pangankita/shared/demo_notice.dart';

const Color _green = PanganKitaColors.brandPrimary;
const Color _ink = PanganKitaColors.inkDeep;
const Color _muted = PanganKitaColors.textSecondaryCool;
const double _space = PanganKitaSpacing.md;
const double _small = PanganKitaSpacing.sm;
const double _tiny = PanganKitaSpacing.xs;
const _radius = BorderRadius.all(Radius.circular(PanganKitaRadii.control));
const _sampleStart = TimeOfDay(hour: 18, minute: 0);
const _sampleEnd = TimeOfDay(hour: 20, minute: 0);
const _totalSteps = 3;
const _exampleCompleted = 2;
const _hoursWidth = 300.0;
const _largeScale = 1.25;
const _minimumTapTarget = 48.0;
const _instructionMaxLines = 4;
const _fieldBorder = Color(0xFF82888B);

enum _PickupBoundary { start, end }

extension _SetupLocale on BuildContext {
  AppLocalizations get setupStrings =>
      i18n ?? lookupAppLocalizations(const Locale('id'));
}

/// Store setup preview. It does not update an account or a real pickup window.
class MerchantStoreSetupPage extends StatefulWidget {
  /// Creates the setup preview with an optional caller-owned session draft.
  const new({this.draft, super.key});

  /// The saved settings for this merchant preview route, never persisted.
  final ValueNotifier<MerchantStoreSetupDraft?>? draft;

  @override
  State<MerchantStoreSetupPage> createState() => _MerchantStoreSetupPageState();
}

class _MerchantStoreSetupPageState extends State<MerchantStoreSetupPage> {
  final _instructions = TextEditingController();
  TimeOfDay _start = _sampleStart;
  TimeOfDay _end = _sampleEnd;
  var _initialized = false;
  var _saved = false;
  var _invalidRange = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final draft = widget.draft?.value;
    _start = draft?.start ?? _sampleStart;
    _end = draft?.end ?? _sampleEnd;
    _instructions.text =
        draft?.instructions ??
        context.setupStrings.merchantSetupExampleDirections;
    _saved = draft != null;
  }

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  Future<void> _pickTime(_PickupBoundary boundary) async {
    final selected = await showTimePicker(
      context: context,
      initialTime: boundary == _PickupBoundary.start ? _start : _end,
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => _ClockDialog(child: child),
    );
    if (!mounted || selected == null) return;
    setState(() {
      if (boundary == _PickupBoundary.start) {
        _start = selected;
      } else {
        _end = selected;
      }
      _saved = false;
      _invalidRange = false;
    });
  }

  void _save({bool returnToSurplus = false}) {
    FocusScope.of(context).unfocus();
    final strings = context.setupStrings;
    final draft = widget.draft;
    if (draft == null) {
      DemoNotice.show(context, strings.merchantSetupSaveUnavailable);
      return;
    }
    if (_end.compareTo(_start) <= 0) {
      setState(() => _invalidRange = true);
      DemoNotice.show(context, strings.merchantSetupRangeError);
      return;
    }
    draft.value = (
      start: _start,
      end: _end,
      instructions: _instructions.text.trim(),
    );
    setState(() => _saved = true);
    DemoNotice.show(context, strings.merchantSetupSaved);
    if (returnToSurplus) Navigator.maybePop(context).ignore();
  }

  void _editInstructions(String _) {
    if (_saved) setState(() => _saved = false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _SetupHeader(onSave: _save),
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(_space),
                children: [
                  Text(
                    strings.merchantSetupIntro,
                    style: const TextStyle(color: _muted),
                  ),
                  const SizedBox(height: _space),
                  const _StoreSummary(),
                  _SetupProgress(saved: _saved),
                  const _SamplePrerequisites(),
                  _PickupHours(
                    hours: (start: _start, end: _end),
                    onPick: (boundary) => _pickTime(boundary).ignore(),
                    invalid: _invalidRange,
                  ),
                  _PickupInstructions(
                    controller: _instructions,
                    onChanged: _editInstructions,
                  ),
                  _SetupActions(onContinue: () => _save(returnToSurplus: true)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClockDialog extends StatelessWidget {
  const new({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
    child: child ?? const SizedBox.shrink(),
  );
}

class _SetupHeader extends StatelessWidget {
  const new({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: _small),
      child: Row(
        children: [
          const BackButton(),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                strings.merchantSetupTitle,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(color: _ink),
              ),
            ),
          ),
          TextButton(
            onPressed: onSave,
            child: Text(strings.merchantSetupSave, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}

class _StoreSummary extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: PanganKitaColors.savingsSurface,
          foregroundColor: _green,
          child: Icon(Icons.storefront_outlined),
        ),
        title: Text(
          strings.merchantSetupStoreName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(strings.merchantSetupRegion),
      ),
    );
  }
}

class _SetupProgress extends StatelessWidget {
  const new({required this.saved});

  final bool saved;

  @override
  Widget build(BuildContext context) {
    final completed = saved ? _totalSteps : _exampleCompleted;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _space),
      child: Row(
        spacing: _small,
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                context.setupStrings.merchantSetupProgress(completed),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
          Expanded(
            child: ExcludeSemantics(
              child: LinearProgressIndicator(
                value: completed / _totalSteps,
                color: _green,
                backgroundColor: PanganKitaColors.borderNeutral,
                borderRadius: _radius,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SamplePrerequisites extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    final steps = [
      (
        name: strings.merchantSetupProfile,
        detail: strings.merchantSetupProfileHelp,
      ),
      (
        name: strings.merchantSetupPickupLocation,
        detail: strings.merchantSetupPickupLocationHelp,
      ),
    ];
    return Column(
      children: [
        const Divider(height: 1, color: PanganKitaColors.borderNeutral),
        for (final (:name, :detail) in steps) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(
              backgroundColor: PanganKitaColors.savingsSurface,
              foregroundColor: _green,
              child: Icon(Icons.check_circle_outline),
            ),
            title: Text(name, style: Theme.of(context).textTheme.titleSmall),
            subtitle: Text(detail),
            trailing: TextButton(
              onPressed: null,
              child: Text(strings.uiChange),
            ),
          ),
          const Divider(height: 1, color: PanganKitaColors.borderNeutral),
        ],
      ],
    );
  }
}

class _PickupHours extends StatelessWidget {
  const new({required this.hours, required this.onPick, required this.invalid});

  final ({TimeOfDay start, TimeOfDay end}) hours;
  final ValueChanged<_PickupBoundary> onPick;
  final bool invalid;

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _space),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _small,
        children: [
          Row(
            spacing: _small,
            children: [
              const Icon(Icons.schedule_outlined, color: _green),
              Expanded(
                child: Text(
                  strings.merchantSetupHours,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          _TimeFields(hours: hours, onPick: onPick),
          Text(
            strings.merchantSetupZone,
            style: const TextStyle(color: _muted),
          ),
          if (invalid)
            Semantics(
              liveRegion: true,
              child: Text(
                strings.merchantSetupRangeError,
                style: const TextStyle(color: PanganKitaColors.danger),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimeFields extends StatelessWidget {
  const new({required this.hours, required this.onPick});

  final ({TimeOfDay start, TimeOfDay end}) hours;
  final ValueChanged<_PickupBoundary> onPick;

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    final start = _TimeButton(
      label: strings.merchantSetupStart,
      time: hours.start,
      onPressed: () => onPick(_PickupBoundary.start),
    );
    final end = _TimeButton(
      label: strings.merchantSetupEnd,
      time: hours.end,
      onPressed: () => onPick(_PickupBoundary.end),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < _hoursWidth || scale > _largeScale) {
          return Column(spacing: _small, children: [start, end]);
        }
        return Row(
          spacing: _small,
          children: [
            Expanded(child: start),
            Expanded(child: end),
          ],
        );
      },
    );
  }
}

class _TimeButton extends StatelessWidget {
  const new({required this.label, required this.time, required this.onPressed});

  final String label;
  final TimeOfDay time;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final formatted = MaterialLocalizations.of(context)
        .formatTimeOfDay(time, alwaysUse24HourFormat: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _tiny,
      children: [
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        OutlinedButton.icon(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            alignment: AlignmentDirectional.centerStart,
            minimumSize: const Size(0, _minimumTapTarget),
            backgroundColor: Colors.white,
            foregroundColor: _ink,
            side: const BorderSide(color: _fieldBorder),
          ),
          icon: const Icon(Icons.access_time),
          label: Text(formatted, semanticsLabel: [label, formatted].join(', ')),
        ),
      ],
    );
  }
}

class _PickupInstructions extends StatelessWidget {
  const new({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _small,
      children: [
        TextField(
          controller: controller,
          onChanged: onChanged,
          minLines: 2,
          maxLines: _instructionMaxLines,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: strings.merchantSetupDirections,
            alignLabelWithHint: true,
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: _fieldBorder),
              borderRadius: _radius,
            ),
          ),
        ),
        Text(
          strings.merchantSetupLocalOnly,
          style: const TextStyle(color: _muted),
        ),
      ],
    );
  }
}

class _SetupActions extends StatelessWidget {
  const new({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final strings = context.setupStrings;
    return Padding(
      padding: const EdgeInsets.only(top: _space),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton(
            onPressed: onContinue,
            child: Text(
              strings.merchantSetupSaveContinue,
              textAlign: TextAlign.center,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.maybePop(context).ignore(),
            child: Text(
              strings.merchantSetupLater,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
