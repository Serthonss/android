part of 'merchant_pickup_verification_page.dart';

const _codeLength = 6;
const _previewNoticeFontSize = 12.0;
const _headerTop = 12.0;
const _headerBottom = 20.0;

class _PickupHeader extends StatelessWidget {
  const new({required this.title, required this.matched});

  final String title;
  final bool matched;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      _itemSpacing,
      _headerTop,
      _pageGutter,
      _headerBottom,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BackButton(color: PanganKitaColors.inkDeep),
        const SizedBox(width: _itemSpacing),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: I18nText(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: PanganKitaColors.inkDeep,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              I18nText(
                matched
                    ? 'Verifikasi contoh sebelum makanan diserahkan'
                    : 'Toko Roti Sore · Medan',
                style: const TextStyle(
                  color: PanganKitaColors.textSecondaryCool,
                ),
              ),
              const SizedBox(height: PanganKitaSpacing.xs),
              const I18nText(
                _demoNotice,
                style: TextStyle(
                  color: PanganKitaColors.brandPrimaryStrong,
                  fontSize: _previewNoticeFontSize,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PickupCodeEntry extends StatelessWidget {
  const new({
    required this.form,
    required this.cameraUnavailable,
    required this.onToggleCamera,
  });

  final _CodeInput form;
  final bool cameraUnavailable;
  final VoidCallback onToggleCamera;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (cameraUnavailable) ...[
        const _StatusHero(
          icon: Icons.no_photography_outlined,
          title: 'Kamera tidak tersedia dalam demo',
          subtitle:
              'Tidak ada akses kamera. Gunakan kode contoh secara manual.',
        ),
        const SizedBox(height: _sectionSpacing),
        const Divider(color: PanganKitaColors.borderNeutral),
        const SizedBox(height: _itemSpacing),
      ],
      I18nText(
        'Masukkan kode pengambilan contoh.',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: _itemSpacing),
      const I18nText(
        'Coba 000000 untuk kode cocok atau 000001 untuk status belum pasti. '
        'Jangan gunakan kode pelanggan.',
      ),
      const SizedBox(height: _sectionSpacing),
      form,
      const SizedBox(height: _itemSpacing),
      if (!cameraUnavailable)
        OutlinedButton.icon(
          onPressed: onToggleCamera,
          icon: const Icon(Icons.qr_code_scanner),
          label: const I18nText('Pratinjau pindai QR'),
        ),
    ],
  );
}

class _CodeInput extends StatelessWidget {
  const new({
    required this.controller,
    required this.error,
    required this.onChanged,
    required this.onCheck,
  });

  final TextEditingController controller;
  final String? error;
  final VoidCallback onChanged;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      TextField(
        controller: controller,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: PanganKitaColors.inkDeep,
          fontWeight: FontWeight.w500,
        ),
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        enableSuggestions: false,
        autocorrect: false,
        smartDashesType: SmartDashesType.disabled,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: _codeLength,
        maxLengthEnforcement: MaxLengthEnforcement.none,
        onChanged: (_) => onChanged(),
        onSubmitted: (_) => onCheck(),
        decoration: InputDecoration(
          labelText: translateDisplayText(context, 'Kode pengambilan'),
          hintText: translateDisplayText(context, '6 digit'),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          counterText: '',
          errorText: switch (error) {
            final String message => translateDisplayText(context, message),
            null => null,
          },
          errorMaxLines: _errorLineLimit,
        ),
      ),
      const SizedBox(height: _sectionSpacing),
      FilledButton(
        onPressed: onCheck,
        child: I18nText(error == null ? 'Periksa kode' : 'Periksa lagi'),
      ),
    ],
  );

  static const _errorLineLimit = 4;
}
