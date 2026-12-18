import 'package:flutter/material.dart';
import 'package:pangankita/app/app_routes.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_draft.dart';
import 'package:pangankita/i18n/i18n.dart';

const Color _green = PanganKitaColors.brandPrimary;
const Color _ink = PanganKitaColors.inkDeep;
const Color _muted = PanganKitaColors.textSecondaryCool;
const double _space = PanganKitaSpacing.md;
const _sectionGap = 10.0;
const double _smallGap = PanganKitaSpacing.sm;
const double _tinyGap = PanganKitaSpacing.xs;
const _footerGap = 6.0;
const _samplePackages = 3;
const _stepCount = 3;
const _invalidFieldAlignment = .25;
const _largeTextScale = 1.25;
const _photoWidth = 120.0;
const _controlSize = 48.0;
const _quantityWidth = 88.0;
const _inlinePricesWidth = 340.0;
const _rupiahDigits = 12;
const _percentScale = 100;
const _radius = BorderRadius.all(Radius.circular(PanganKitaRadii.control));
const _fieldOutline = Color(0xFF82888B);
const _editorInput = InputDecoration(
  contentPadding: EdgeInsets.symmetric(horizontal: _space, vertical: 10),
  enabledBorder: OutlineInputBorder(
    borderRadius: _radius,
    borderSide: BorderSide(color: _fieldOutline),
  ),
);
const _croissant = 'assets/prototype/store-croissants.webp';
const _chocolate = 'assets/prototype/roti.webp';
final _rupiahPattern = RegExp(r'^(?:[0-9]+|[0-9]{1,3}(?:\.[0-9]{3})+)$');

extension _EditorLocale on BuildContext {
  AppLocalizations get editorStrings =>
      i18n ?? lookupAppLocalizations(const Locale('id'));
}

/// The details step of the local merchant offer preview.
class MerchantOfferEditorPage extends StatefulWidget {
  /// Creates the editor with an optional draft owned by the surplus route.
  const new({this.draft, super.key});

  /// The saved snapshot while the surplus preview remains open.
  ///
  /// The caller owns this notifier. No changes reach inventory or storage.
  final ValueNotifier<MerchantOfferDraft?>? draft;

  @override
  State<MerchantOfferEditorPage> createState() =>
      _MerchantOfferEditorPageState();
}

class _MerchantOfferEditorPageState extends State<MerchantOfferEditorPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _original = TextEditingController();
  final _surplus = TextEditingController();
  final _contents = TextEditingController();
  var _initialized = false;
  var _category = 0;
  int _packages = _samplePackages;
  var _alternatePhoto = false;
  DateTime? _savedAt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final draft = widget.draft?.value;
    final strings = context.editorStrings;
    _name.text = draft?.name ?? strings.merchantOfferCroissant;
    _original.text = draft?.originalPrice ?? '30.000';
    _surplus.text = draft?.surplusPrice ?? '15.000';
    _contents.text = draft?.contents ?? strings.merchantOfferSampleContents;
    _category = draft?.category ?? 0;
    _packages = draft?.packages ?? _samplePackages;
    _alternatePhoto = draft?.alternatePhoto ?? false;
    _savedAt = draft?.savedAt;
  }

  @override
  void dispose() {
    _name.dispose();
    _original.dispose();
    _surplus.dispose();
    _contents.dispose();
    super.dispose();
  }

  int? get _savings {
    final original = _positiveRupiah(_original.text);
    final surplus = _positiveRupiah(_surplus.text);
    if (original == null || surplus == null || surplus >= original) {
      return null;
    }
    return (original - surplus) * _percentScale ~/ original;
  }

  String? _validateSurplus(String? value) {
    final surplus = _positiveRupiah(value);
    if (surplus == null) return context.editorStrings.merchantOfferPriceError;
    final original = _positiveRupiah(_original.text);
    if (original != null && surplus >= original) {
      return context.editorStrings.merchantOfferDiscountError;
    }
    return null;
  }

  void _saveDraft() {
    FocusScope.of(context).unfocus();
    final savedAt = DateTime.now();
    widget.draft?.value = (
      name: _name.text,
      category: _category,
      originalPrice: _original.text,
      surplusPrice: _surplus.text,
      packages: _packages,
      contents: _contents.text,
      alternatePhoto: _alternatePhoto,
      savedAt: savedAt,
    );
    setState(() => _savedAt = savedAt);
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    final invalid = _form.currentState?.validateGranularly() ?? {};
    if (invalid.isEmpty) {
      _openReview();
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !invalid.first.mounted) return;
    await Scrollable.ensureVisible(
      invalid.first.context,
      alignment: _invalidFieldAlignment,
    );
  }

  void _openReview() {
    final original = _positiveRupiah(_original.text);
    final surplus = _positiveRupiah(_surplus.text);
    if (original == null || surplus == null) return;
    final offer = (
      name: _name.text.trim(),
      originalPrice: original,
      surplusPrice: surplus,
      packages: _packages,
      alternatePhoto: _alternatePhoto,
      savingsPercent: _savings ?? 0,
    );
    Navigator.pushNamed<void>(
      context,
      AppRoutes.merchantOfferReviewPreview,
      arguments: offer,
    ).ignore();
  }

  Future<void> _changePhoto() async {
    final selection = await showDialog<bool>(
      context: context,
      builder: (context) => const _SamplePhotoDialog(),
    );
    if (!mounted || selection == null || selection == _alternatePhoto) return;
    setState(() {
      _alternatePhoto = selection;
      _savedAt = null;
    });
  }

  void _selectCategory(int? category) {
    if (category == null || category == _category) return;
    setState(() {
      _category = category;
      _savedAt = null;
    });
  }

  void _changePackages(int change) => setState(() {
    _packages += change;
    _savedAt = null;
  });

  void _formChanged() => setState(() => _savedAt = null);

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    final details = _EditorForm(
      formKey: _form,
      onChanged: _formChanged,
      sections: [
        const _EditorProgress(),
        _EditorPhoto(
          alternate: _alternatePhoto,
          onChange: () => _changePhoto().ignore(),
        ),
        _RequiredOfferInput(
          label: strings.merchantOfferFoodName,
          controller: _name,
        ),
        _OfferCategory(value: _category, onChanged: _selectCategory),
        _EditorPrices(
          original: _original,
          surplus: _surplus,
          validateSurplus: _validateSurplus,
          savings: _savings,
        ),
        _PackageCount(count: _packages, onChange: _changePackages),
        _RequiredOfferInput(
          label: strings.merchantOfferContents,
          controller: _contents,
          helper: strings.merchantOfferContentsHint,
        ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _EditorHeader(onSave: _saveDraft),
            Expanded(child: details),
          ],
        ),
      ),
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : _EditorFooter(
              onNext: () => _continue().ignore(),
              savedAt: _savedAt,
            ),
    );
  }
}

class _EditorForm extends StatelessWidget {
  const new({
    required this.formKey,
    required this.onChanged,
    required this.sections,
  });

  final GlobalKey<FormState> formKey;
  final VoidCallback onChanged;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    onChanged: onChanged,
    // Keep off-screen fields registered for validation.
    child: SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(
        horizontal: _space,
        vertical: _smallGap,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _sectionGap,
        children: sections,
      ),
    ),
  );
}

class _RequiredOfferInput extends StatelessWidget {
  const new({required this.label, required this.controller, this.helper});

  final String label;
  final TextEditingController controller;
  final String? helper;

  @override
  Widget build(BuildContext context) => _LabeledField(
    label: label,
    child: TextFormField(
      controller: controller,
      decoration: _editorInput.copyWith(helperText: helper, helperMaxLines: 2),
      textInputAction: helper == null
          ? TextInputAction.next
          : TextInputAction.done,
      validator: (value) => value == null || value.trim().isEmpty
          ? context.editorStrings.merchantOfferRequired
          : null,
    ),
  );
}

int? _positiveRupiah(String? text) {
  final value = text?.trim() ?? '';
  if (!_rupiahPattern.hasMatch(value)) return null;
  final digits = value.replaceAll('.', '');
  if (digits.length > _rupiahDigits) return null;
  final amount = int.parse(digits);
  return amount > 0 ? amount : null;
}

class _EditorHeader extends StatelessWidget {
  const new({required this.onSave});

  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8, top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BackButton(color: PanganKitaColors.brandPrimaryStrong),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      strings.merchantOfferTitle,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: PanganKitaColors.brandPrimaryStrong,
                          ),
                    ),
                  ),
                  Text(
                    strings.merchantOfferMerchant,
                    style: const TextStyle(color: _muted),
                  ),
                ],
              ),
            ),
          ),
          Flexible(
            child: TextButton(
              onPressed: onSave,
              child: Text(
                strings.merchantOfferSaveDraft,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorProgress extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.merchantOfferPreview,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: _muted),
        ),
        const SizedBox(height: 4),
        Text(
          strings.merchantOfferStep,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: _ink),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Row(
            spacing: _tinyGap,
            children: [
              for (var step = 0; step < _stepCount; step++)
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: step == 0
                          ? _green
                          : PanganKitaColors.borderNeutral,
                      borderRadius: _radius,
                    ),
                    child: const SizedBox(height: 7),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EditorPhoto extends StatelessWidget {
  const new({required this.alternate, required this.onChange});

  final bool alternate;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    return Row(
      spacing: _space,
      children: [
        SizedBox.square(
          dimension: _photoWidth,
          child: ClipRRect(
            borderRadius: _radius,
            child: Image.asset(
              alternate ? _chocolate : _croissant,
              fit: BoxFit.cover,
              semanticLabel: alternate
                  ? strings.merchantOfferChocolateBread
                  : strings.merchantOfferCroissant,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: onChange,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, _controlSize),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(strings.merchantOfferChangePhoto),
              ),
              const SizedBox(height: 4),
              Text(
                strings.merchantOfferPhotoHelp,
                style: const TextStyle(color: _muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SamplePhotoDialog extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    return SimpleDialog(
      title: Text(strings.merchantOfferChangePhoto),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, false),
          child: Text(strings.merchantOfferCroissant),
        ),
        SimpleDialogOption(
          onPressed: () => Navigator.pop(context, true),
          child: Text(strings.merchantOfferChocolateBread),
        ),
      ],
    );
  }
}

class _OfferCategory extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    final labels = [
      strings.merchantOfferBakery,
      strings.merchantOfferRice,
      strings.merchantOfferSnacks,
    ];
    return _LabeledField(
      label: strings.merchantOfferCategory,
      child: DropdownButtonFormField<int>(
        initialValue: value,
        decoration: _editorInput,
        isExpanded: true,
        onChanged: onChanged,
        items: [
          for (final (index, label) in labels.indexed)
            DropdownMenuItem(
              value: index,
              child: Text(label, overflow: TextOverflow.ellipsis),
            ),
        ],
      ),
    );
  }
}

class _EditorPrices extends StatelessWidget {
  const new({
    required this.original,
    required this.surplus,
    required this.validateSurplus,
    required this.savings,
  });

  final TextEditingController original;
  final TextEditingController surplus;
  final FormFieldValidator<String> validateSurplus;
  final int? savings;

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    final originalPrice = _LabeledField(
      label: strings.merchantOfferOriginalPrice,
      child: TextFormField(
        controller: original,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        decoration: _editorInput.copyWith(prefixText: 'Rp'),
        validator: (value) => _positiveRupiah(value) == null
            ? strings.merchantOfferPriceError
            : null,
      ),
    );
    final surplusPrice = _LabeledField(
      label: strings.merchantOfferSurplusPrice,
      child: TextFormField(
        controller: surplus,
        style: const TextStyle(color: _green, fontWeight: FontWeight.w700),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        decoration: _editorInput.copyWith(
          prefixText: 'Rp',
          prefixStyle: const TextStyle(color: _green),
        ),
        validator: validateSurplus,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: _smallGap,
      children: [
        _PriceLayout(original: originalPrice, surplus: surplusPrice),
        if (savings case final percent? when percent > 0)
          Chip(
            visualDensity: VisualDensity.compact,
            backgroundColor: PanganKitaColors.savingsSurface,
            side: BorderSide.none,
            avatar: const Icon(Icons.sell_outlined, color: _green),
            label: Text(
              strings.merchantOfferSavings(percent),
              style: const TextStyle(color: _green),
            ),
          ),
      ],
    );
  }
}

class _PriceLayout extends StatelessWidget {
  const new({required this.original, required this.surplus});

  final Widget original;
  final Widget surplus;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(1);
      if (constraints.maxWidth < _inlinePricesWidth ||
          textScale > _largeTextScale) {
        return Column(spacing: _space, children: [original, surplus]);
      }
      return Row(
        spacing: _space,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: original),
          Expanded(child: surplus),
        ],
      );
    },
  );
}

class _PackageCount extends StatelessWidget {
  const new({required this.count, required this.onChange});

  final int count;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    return _LabeledField(
      label: strings.merchantOfferPackages,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _tinyGap,
        children: [
          _PackageStepper(count: count, onChange: onChange),
          Text(
            strings.merchantOfferPackagesHelp,
            style: const TextStyle(color: _muted),
          ),
        ],
      ),
    );
  }
}

class _PackageStepper extends StatelessWidget {
  const new({required this.count, required this.onChange});

  final int count;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _fieldOutline),
        borderRadius: _radius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: count > 1 ? () => onChange(-1) : null,
            tooltip: strings.merchantOfferRemovePack,
            icon: const Icon(Icons.remove),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border.symmetric(
                vertical: BorderSide(color: _fieldOutline),
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: _quantityWidth,
                minHeight: _controlSize,
              ),
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '$count',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => onChange(1),
            tooltip: strings.merchantOfferAddPack,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const new({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: _tinyGap,
    children: [
      ExcludeSemantics(
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
        ),
      ),
      Semantics(label: label, child: child),
    ],
  );
}

class _EditorFooter extends StatelessWidget {
  const new({required this.onNext, required this.savedAt});

  final VoidCallback onNext;
  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final strings = context.editorStrings;
    final saved = savedAt;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(
        horizontal: _space,
        vertical: _smallGap,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: _footerGap,
        children: [
          const Divider(height: 1),
          if (saved == null)
            Text(
              strings.merchantOfferLocalOnly,
              style: const TextStyle(color: _muted),
              textAlign: TextAlign.center,
            )
          else
            Semantics(
              liveRegion: true,
              child: Row(
                spacing: _smallGap,
                children: [
                  const Icon(Icons.check, color: _green),
                  Expanded(
                    child: Text(
                      strings.merchantOfferSaved(
                        TimeOfDay.fromDateTime(saved).format(context),
                      ),
                      style: const TextStyle(color: _green),
                    ),
                  ),
                ],
              ),
            ),
          FilledButton(
            onPressed: onNext,
            child: Text(strings.merchantOfferNext, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
