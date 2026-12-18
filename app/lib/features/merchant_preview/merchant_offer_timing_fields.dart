part of 'merchant_offer_timing_page.dart';

class _MerchantOfferTimingFields extends StatelessWidget {
  const new({
    required this.current,
    required this.onPick,
    required this.onStorage,
    required this.onNote,
    required this.storeNote,
    required this.customerNote,
  });

  final MerchantOfferTimingDraft current;
  final Future<void> Function(_TimingField) onPick;
  final ValueChanged<MerchantOfferStorageExample?> onStorage;
  final ValueChanged<String> onNote;
  final TextEditingController storeNote;
  final TextEditingController customerNote;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return ListView(
      padding: const EdgeInsets.all(_gutter),
      children: [
        _StageMeter(copy.merchantTimingStep),
        const SizedBox(height: _gap),
        _Note(copy.merchantTimingNotice),
        const SizedBox(height: _gutter),
        _CalendarFields(current: current, onPick: onPick),
        const SizedBox(height: _gutter),
        _StorageFields(
          choice: current.storage,
          onStorage: onStorage,
          storeNote: storeNote,
          customerNote: customerNote,
          onNote: onNote,
        ),
      ],
    );
  }
}

class _CalendarFields extends StatelessWidget {
  const new({required this.current, required this.onPick});

  final MerchantOfferTimingDraft current;
  final Future<void> Function(_TimingField) onPick;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DatedMoment(
          label: copy.merchantTimingPrepared,
          date: current.preparedDay,
          time: current.preparedTime,
          dateField: _TimingField.preparedDay,
          timeField: _TimingField.preparedTime,
          onPick: onPick,
        ),
        const SizedBox(height: _gutter),
        _DatedMoment(
          label: copy.merchantTimingLimit,
          date: current.limitDay,
          time: current.limitTime,
          dateField: _TimingField.limitDay,
          timeField: _TimingField.limitTime,
          onPick: onPick,
        ),
        const SizedBox(height: _gap),
        _Note(copy.merchantTimingCondition),
        const SizedBox(height: _gutter),
        _PickupFields(current: current, onPick: onPick),
      ],
    );
  }
}

class _DatedMoment extends StatelessWidget {
  const new({
    required this.label,
    required this.date,
    required this.time,
    required this.dateField,
    required this.timeField,
    required this.onPick,
  });

  final String label;
  final DateTime? date;
  final TimeOfDay? time;
  final _TimingField dateField;
  final _TimingField timeField;
  final Future<void> Function(_TimingField) onPick;

  @override
  Widget build(BuildContext context) {
    final day = date;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TimingHeading(label),
        _TimingPair(
          first: _Picker(
            field: dateField,
            icon: Icons.calendar_today_outlined,
            value: day == null
                ? null
                : MaterialLocalizations.of(context).formatShortDate(day),
            onPick: onPick,
          ),
          second: _TimeField(field: timeField, time: time, onPick: onPick),
        ),
      ],
    );
  }
}

class _PickupFields extends StatelessWidget {
  const new({required this.current, required this.onPick});

  final MerchantOfferTimingDraft current;
  final Future<void> Function(_TimingField) onPick;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TimingHeading(copy.merchantTimingPickup),
        _Note(copy.merchantTimingSameDay),
        _TimingPair(
          first: _TimeField(
            field: _TimingField.pickupStart,
            time: current.pickupStart,
            onPick: onPick,
          ),
          second: _TimeField(
            field: _TimingField.pickupEnd,
            time: current.pickupEnd,
            onPick: onPick,
          ),
        ),
      ],
    );
  }
}

class _StorageFields extends StatelessWidget {
  const new({
    required this.choice,
    required this.onStorage,
    required this.storeNote,
    required this.customerNote,
    required this.onNote,
  });

  final MerchantOfferStorageExample? choice;
  final ValueChanged<MerchantOfferStorageExample?> onStorage;
  final TextEditingController storeNote;
  final TextEditingController customerNote;
  final ValueChanged<String> onNote;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TimingHeading(copy.merchantTimingStorage),
        DropdownButtonFormField<MerchantOfferStorageExample>(
          initialValue: choice,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: copy.merchantTimingStorageSelect,
          ),
          onChanged: onStorage,
          items: [
            for (final value in MerchantOfferStorageExample.values)
              DropdownMenuItem(
                value: value,
                child: Text(_storageLabel(value, copy)),
              ),
          ],
        ),
        const SizedBox(height: _gutter),
        TextFormField(
          controller: storeNote,
          decoration: InputDecoration(labelText: copy.merchantTimingStoreNote),
          onChanged: onNote,
        ),
        const SizedBox(height: _gutter),
        TextFormField(
          controller: customerNote,
          decoration: InputDecoration(
            labelText: copy.merchantTimingAfterPickup,
            helperText: copy.merchantTimingCustomerNote,
            helperMaxLines: _helperLines,
          ),
          minLines: _noteMinLines,
          maxLines: _noteMaxLines,
          textInputAction: TextInputAction.done,
          onChanged: onNote,
        ),
      ],
    );
  }

  static const _helperLines = 3;
  static const _noteMinLines = 2;
  static const _noteMaxLines = 4;

  String _storageLabel(
    MerchantOfferStorageExample value,
    AppLocalizations copy,
  ) => switch (value) {
    MerchantOfferStorageExample.chilled => copy.merchantTimingChilled,
    MerchantOfferStorageExample.frozen => copy.merchantTimingFrozen,
    MerchantOfferStorageExample.room => copy.merchantTimingRoom,
    MerchantOfferStorageExample.unknown => copy.merchantTimingUnknown,
  };
}

class _TimeField extends StatelessWidget {
  const new({required this.field, required this.time, required this.onPick});

  final _TimingField field;
  final TimeOfDay? time;
  final Future<void> Function(_TimingField) onPick;

  @override
  Widget build(BuildContext context) {
    final selection = time;

    return _Picker(
      field: field,
      icon: Icons.schedule_outlined,
      value: selection == null
          ? null
          : MaterialLocalizations.of(context)
                .formatTimeOfDay(selection, alwaysUse24HourFormat: true),
      onPick: onPick,
    );
  }
}

class _Picker extends StatelessWidget {
  const new({
    required this.field,
    required this.icon,
    required this.value,
    required this.onPick,
  });

  final _TimingField field;
  final IconData icon;
  final String? value;
  final Future<void> Function(_TimingField) onPick;

  @override
  Widget build(BuildContext context) {
    final label = field.label(_copy(context));

    return Tooltip(
      message: label,
      child: OutlinedButton.icon(
        onPressed: () => onPick(field).ignore(),
        style: OutlinedButton.styleFrom(
          foregroundColor: _ink,
          minimumSize: const Size.fromHeight(_controlHeight),
          alignment: AlignmentDirectional.centerStart,
        ),
        icon: Icon(icon),
        label: Text(value ?? label),
      ),
    );
  }
}

class _TimingPair extends StatelessWidget {
  const new({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        _canPair(context, constraints, width: _wideFields)
        ? Row(
            children: [
              Expanded(child: first),
              const SizedBox(width: _gap),
              Expanded(child: second),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              first,
              const SizedBox(height: _gap),
              second,
            ],
          ),
  );
}

class _StageMeter extends StatelessWidget {
  const new(this.label);

  final String label;
  static const _stages = 3;
  static const _complete = 2;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _TimingHeading(label),
      const SizedBox(height: _gap),
      ExcludeSemantics(
        child: Row(
          children: [
            for (var index = 0; index < _stages; index++) ...[
              if (index > 0) const SizedBox(width: PanganKitaSpacing.xs),
              Expanded(
                child: SizedBox(
                  height: PanganKitaSpacing.xs,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: index < _complete
                          ? _green
                          : PanganKitaColors.borderNeutral,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(PanganKitaRadii.control),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class _TimingHeading extends StatelessWidget {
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

class _Note extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) =>
      Text(label, style: const TextStyle(color: _muted));
}
