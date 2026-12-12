import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../core/error/failure.dart';
import '../domain/voice.dart';

/// Asks for the Sarvam key. Returns true when a key was saved.
Future<bool> showKeySheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      barrierColor: AppColors.overlay,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const KeySheet(),
    ) ??
    false;

class KeySheet extends StatefulWidget {
  const KeySheet({super.key});

  @override
  State<KeySheet> createState() => _KeySheetState();
}

enum _Check { idle, testing, valid, invalid, network }

class _KeySheetState extends State<KeySheet> {
  final _keys = sl<SpeechKeyStore>();
  late final _controller = TextEditingController(text: _keys.key ?? '');
  late bool _remember = _keys.remembered;
  bool _obscure = true;
  _Check _check = _Check.idle;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await _keys.set(_controller.text, remember: _remember);
    if (mounted) Navigator.pop(context, _keys.hasKey);
  }

  Future<void> _test() async {
    setState(() => _check = _Check.testing);
    final result = await sl<SpeechToText>().validate(_controller.text);
    if (!mounted) return;
    setState(
      () => _check = switch (result) {
        Ok() => _Check.valid,
        Err(failure: InvalidKeyFailure()) => _Check.invalid,
        Err() => _Check.network,
      },
    );
  }

  Future<void> _forget() async {
    await _keys.clear();
    if (mounted) Navigator.pop(context, false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final empty = _controller.text.trim().isEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 12),
              Text(l.keyTitle, style: AppText.heading(22)),
              const SizedBox(height: 8),
              Text(l.keyBody, style: AppText.body(14, color: AppColors.muted)),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                autofocus: !_keys.hasKey,
                obscureText: _obscure,
                autocorrect: false,
                enableSuggestions: false,
                style: AppText.body(15),
                decoration: InputDecoration(
                  hintText: l.keyHint,
                  suffixIcon: IconButton(
                    tooltip: l.keyHint,
                    icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                onChanged: (_) => setState(() => _check = _Check.idle),
                onSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _remember,
                onChanged: (v) => setState(() => _remember = v),
                title: Text(l.keyRemember, style: AppText.body(14, weight: FontWeight.w600)),
                subtitle: Text(l.keyRememberSub, style: AppText.body(12, color: AppColors.muted)),
              ),
              if (_check != _Check.idle) ...[
                _CheckLine(check: _check),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlineButtonX(
                      label: l.keyTest,
                      onPressed: empty || _check == _Check.testing ? null : _test,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(label: l.keySave, onPressed: empty ? null : _save),
                  ),
                ],
              ),
              if (_keys.hasKey) ...[
                const SizedBox(height: 8),
                Center(child: LinkButton(label: l.keyForget, color: AppColors.error, onPressed: _forget)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckLine extends StatelessWidget {
  const _CheckLine({required this.check});
  final _Check check;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (icon, color, text) = switch (check) {
      _Check.valid => (Icons.check_circle_outline, AppColors.successText, l.keyValid),
      _Check.invalid => (Icons.error_outline, AppColors.errorText, l.keyInvalid),
      _Check.network => (Icons.wifi_off, AppColors.muted, l.keyNetwork),
      _Check.testing || _Check.idle => (Icons.hourglass_empty, AppColors.muted, l.keyTesting),
    };
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Expanded(child: Text(text, style: AppText.body(13, weight: FontWeight.w600, color: color))),
        ],
      ),
    );
  }
}
