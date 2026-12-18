import 'package:flutter/material.dart';
import 'package:pangankita/app/pangan_kita_theme.dart';
import 'package:pangankita/features/merchant_preview/merchant_offer_ingredients_draft.dart';
import 'package:pangankita/i18n/i18n.dart';

part 'merchant_offer_ingredients_fields.dart';

const double _gap = PanganKitaSpacing.sm;
const double _gutter = PanganKitaSpacing.md;
const Color _green = PanganKitaColors.brandPrimaryStrong;
const Color _ink = PanganKitaColors.inkDeep;
const Color _muted = PanganKitaColors.textSecondaryCool;
const _wideHeader = 350.0;
const _largerText = 1.25;

/// The merchant's third offline offer step; this is not a food declaration.
class MerchantOfferIngredientsPage extends StatefulWidget {
  /// Shares the open Editor's in-memory [draft], if provided.
  const new({this.draft, super.key});

  /// Scope is one open Editor session; this does not persist or send anything.
  final ValueNotifier<MerchantOfferIngredientsDraft?>? draft;

  @override
  State<MerchantOfferIngredientsPage> createState() =>
      _MerchantOfferIngredientsPageState();
}

class _MerchantOfferIngredientsPageState
    extends State<MerchantOfferIngredientsPage> {
  late final _ingredients = TextEditingController(
    text: widget.draft?.value?.ingredients,
  );
  late final _specialNotes = TextEditingController(
    text: widget.draft?.value?.specialNotes,
  );
  late Set<MerchantOfferAllergen>? _allergens = widget.draft?.value?.allergens;
  late MerchantOfferCrossContact? _crossContact =
      widget.draft?.value?.crossContact;
  late bool _reviewed = widget.draft?.value?.reviewed ?? false;
  late bool _saved = widget.draft?.value != null;
  String? _feedback;

  @override
  void dispose() {
    _ingredients.dispose();
    _specialNotes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _IngredientHeader(onSave: _save),
          const Divider(height: 1, color: PanganKitaColors.borderNeutral),
          Expanded(
            child: _MerchantOfferIngredientsFields(
              textInputs: _IngredientTextInputs(
                ingredients: _ingredients,
                specialNotes: _specialNotes,
                onChanged: _onTextChange,
              ),
              allergens: _AllergenChoices(
                selected: _allergens,
                onToggle: _toggleAllergen,
                onNone: _toggleNone,
              ),
              crossContact: _CrossContactField(
                value: _crossContact,
                onChanged: _selectCrossContact,
              ),
              confirm: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _reviewed,
                onChanged: _confirm,
                title: Text(_copy(context).merchantIngredientsConfirmed),
              ),
            ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom == 0
        ? _IngredientFooter(
            saved: _saved,
            feedback: _feedback,
            onReview: _review,
          )
        : null,
  );

  void _save() {
    FocusScope.of(context).unfocus();
    widget.draft?.value = MerchantOfferIngredientsDraft(
      ingredients: _ingredients.text,
      specialNotes: _specialNotes.text,
      allergens: _allergens,
      crossContact: _crossContact,
      reviewed: _reviewed,
    );
    setState(() {
      _saved = true;
      _feedback = null;
    });
  }

  void _review() {
    FocusScope.of(context).unfocus();
    setState(() => _feedback = _reviewFeedback(_copy(context)));
  }

  String _reviewFeedback(AppLocalizations copy) {
    if (_ingredients.text.trim().isEmpty) {
      return copy.merchantIngredientsRequired;
    }
    if (_allergens == null) return copy.merchantIngredientsAllergenRequired;
    if (!_reviewed) return copy.merchantIngredientsReviewRequired;
    return copy.merchantIngredientsNextUnavailable;
  }

  void _toggleAllergen(MerchantOfferAllergen item, {required bool checked}) {
    final prior = _allergens ?? const <MerchantOfferAllergen>{};
    final choices = checked ? {...prior, item} : prior.difference({item});
    _edit(
      () => _allergens = choices.isEmpty ? null : Set.unmodifiable(choices),
    );
  }

  void _toggleNone(bool checked) =>
      _edit(() => _allergens = checked ? const {} : null);

  void _selectCrossContact(MerchantOfferCrossContact? value) =>
      _edit(() => _crossContact = value);

  void _onTextChange(String _) {
    if (_saved || _reviewed || _feedback != null) setState(_resetFlags);
  }

  void _confirm(bool? checked) => setState(() {
    _reviewed = checked ?? false;
    _saved = false;
    _feedback = null;
  });

  void _edit(VoidCallback update) => setState(() {
    update();
    _resetFlags();
  });

  void _resetFlags() {
    _saved = false;
    _reviewed = false;
    _feedback = null;
  }
}

class _IngredientHeader extends StatelessWidget {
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
      padding: const EdgeInsets.symmetric(horizontal: _gap),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide =
              constraints.maxWidth >= _wideHeader &&
              MediaQuery.textScalerOf(context).scale(1) <= _largerText;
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
                        _IngredientHeading(copy.merchantIngredientsTitle),
                        _IngredientSubtext(copy.merchantOfferMerchant),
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

class _IngredientFooter extends StatelessWidget {
  const new({
    required this.saved,
    required this.feedback,
    required this.onReview,
  });

  final bool saved;
  final String? feedback;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);
    final status = feedback ?? (saved ? copy.merchantIngredientsSaved : null);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _gutter,
          vertical: _gap,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (status != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  status,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: feedback == null
                        ? _green
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            FilledButton(
              onPressed: onReview,
              child: Text(
                copy.merchantIngredientsNext,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

AppLocalizations _copy(BuildContext context) =>
    context.i18n ?? lookupAppLocalizations(const Locale('id'));

class _IngredientHeading extends StatelessWidget {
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

class _IngredientSubtext extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) =>
      Text(label, style: const TextStyle(color: _muted));
}
