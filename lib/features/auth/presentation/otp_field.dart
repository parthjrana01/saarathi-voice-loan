import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';

/// Six boxes driven by one invisible text field.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    required this.onChanged,
    required this.error,
    required this.semanticLabel,
  });

  final ValueChanged<String> onChanged;
  final bool error;
  final String semanticLabel;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  /// The mobile field still has focus when the boxes appear, so autofocus
  /// alone would not move the cursor here.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void didUpdateWidget(OtpField old) {
    super.didUpdateWidget(old);
    if (widget.error && !old.error) {
      _controller.clear();
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < 6; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      width: 1.5,
                      color: widget.error
                          ? AppColors.error
                          : (i < text.length ||
                                (_focus.hasFocus && i == text.length))
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    i < text.length ? text[i] : '',
                    style: AppText.body(20, weight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ],
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              keyboardType: TextInputType.number,
              maxLength: 6,
              showCursor: false,
              enableInteractiveSelection: false,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                counterText: '',
                semanticCounterText: '',
                labelText: widget.semanticLabel,
              ),
              onChanged: (v) {
                setState(() {});
                widget.onChanged(v);
              },
              onTap: () => setState(() {}),
            ),
          ),
        ),
      ],
    );
  }
}
