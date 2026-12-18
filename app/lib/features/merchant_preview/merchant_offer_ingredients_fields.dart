part of 'merchant_offer_ingredients_page.dart';

class _MerchantOfferIngredientsFields extends StatelessWidget {
  const new({
    required this.textInputs,
    required this.allergens,
    required this.crossContact,
    required this.confirm,
  });

  final _IngredientTextInputs textInputs;
  final _AllergenChoices allergens;
  final _CrossContactField crossContact;
  final CheckboxListTile confirm;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);
    return ListView(
      padding: const EdgeInsets.all(_gutter),
      children: [
        _IngredientStage(copy.merchantIngredientsStep),
        const SizedBox(height: _gap),
        _IngredientSubtext(copy.merchantIngredientsNotice),
        const SizedBox(height: _gutter),
        textInputs,
        const SizedBox(height: _gutter),
        allergens,
        const SizedBox(height: _gutter),
        crossContact,
        const SizedBox(height: _gap),
        confirm,
      ],
    );
  }
}

class _IngredientStage extends StatelessWidget {
  const new(this.label);

  static const _segments = 3;
  static const _barHeight = 4.0;

  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _IngredientHeading(label),
      const SizedBox(height: _gap),
      ExcludeSemantics(
        child: Row(
          spacing: PanganKitaSpacing.xs,
          children: [
            for (var index = 0; index < _segments; index++)
              const Expanded(
                child: SizedBox(
                  height: _barHeight,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: _green,
                      shape: StadiumBorder(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class _IngredientTextInputs extends StatelessWidget {
  const new({
    required this.ingredients,
    required this.specialNotes,
    required this.onChanged,
  });

  static const _startingLines = 2;
  static const _visibleLines = 4;

  final TextEditingController ingredients;
  final TextEditingController specialNotes;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IngredientHeading(copy.merchantIngredientsMain),
        const SizedBox(height: PanganKitaSpacing.xs),
        TextFormField(
          controller: ingredients,
          minLines: _startingLines,
          maxLines: _visibleLines,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: copy.merchantIngredientsMainHint,
          ),
        ),
        const SizedBox(height: _gutter),
        _IngredientHeading(copy.merchantIngredientsSpecial),
        const SizedBox(height: PanganKitaSpacing.xs),
        TextFormField(
          controller: specialNotes,
          minLines: _startingLines,
          maxLines: _visibleLines,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: copy.merchantIngredientsSpecialHint,
          ),
        ),
      ],
    );
  }
}

class _AllergenChoices extends StatelessWidget {
  const new({
    required this.selected,
    required this.onToggle,
    required this.onNone,
  });

  final Set<MerchantOfferAllergen>? selected;
  final void Function(MerchantOfferAllergen, {required bool checked}) onToggle;
  final ValueChanged<bool> onNone;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _IngredientHeading(copy.merchantIngredientsAllergens),
        _IngredientSubtext(copy.merchantIngredientsAllergenHint),
        const SizedBox(height: PanganKitaSpacing.xs),
        Wrap(
          spacing: _gap,
          children: [
            for (final item in MerchantOfferAllergen.values)
              _AllergenChip(
                item: item,
                selected: selected?.contains(item) ?? false,
                onSelected: (checked) => onToggle(item, checked: checked),
              ),
          ],
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: selected?.isEmpty ?? false,
          onChanged: (checked) => onNone(checked ?? false),
          title: Text(copy.merchantIngredientsNone),
        ),
      ],
    );
  }
}

class _AllergenChip extends StatelessWidget {
  const new({
    required this.item,
    required this.selected,
    required this.onSelected,
  });

  final MerchantOfferAllergen item;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);
    final (:label, :icon) = switch (item) {
      MerchantOfferAllergen.wheat => (
        label: copy.merchantIngredientsWheat,
        icon: Icons.grass,
      ),
      MerchantOfferAllergen.milk => (
        label: copy.merchantIngredientsMilk,
        icon: Icons.local_drink_outlined,
      ),
      MerchantOfferAllergen.egg => (
        label: copy.merchantIngredientsEgg,
        icon: Icons.egg_outlined,
      ),
      MerchantOfferAllergen.peanut => (
        label: copy.merchantIngredientsPeanut,
        icon: Icons.spa_outlined,
      ),
      MerchantOfferAllergen.soy => (
        label: copy.merchantIngredientsSoy,
        icon: Icons.eco_outlined,
      ),
      MerchantOfferAllergen.seafood => (
        label: copy.merchantIngredientsSeafood,
        icon: Icons.set_meal_outlined,
      ),
    };

    return FilterChip(
      selected: selected,
      onSelected: onSelected,
      side: selected ? const BorderSide(color: _green) : null,
      selectedColor: PanganKitaColors.positiveSurface,
      labelPadding: const EdgeInsets.symmetric(
        horizontal: PanganKitaSpacing.xs,
      ),
      avatar: selected ? null : Icon(icon, size: _gutter, color: _green),
      label: Text(label),
    );
  }
}

class _CrossContactField extends StatelessWidget {
  const new({required this.value, required this.onChanged});

  final MerchantOfferCrossContact? value;
  final ValueChanged<MerchantOfferCrossContact?> onChanged;

  @override
  Widget build(BuildContext context) {
    final copy = _copy(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _IngredientHeading(copy.merchantIngredientsCross),
        const SizedBox(height: PanganKitaSpacing.xs),
        DropdownButtonFormField<MerchantOfferCrossContact>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: copy.merchantIngredientsCrossSelect,
          ),
          onChanged: onChanged,
          items: [
            DropdownMenuItem(
              value: MerchantOfferCrossContact.unknown,
              child: Text(copy.merchantIngredientsCrossUnknown),
            ),
            DropdownMenuItem(
              value: MerchantOfferCrossContact.possible,
              child: Text(copy.merchantIngredientsCrossPossible),
            ),
          ],
        ),
        const SizedBox(height: _gap),
        _IngredientSubtext(copy.merchantIngredientsAllergenCaution),
      ],
    );
  }
}
