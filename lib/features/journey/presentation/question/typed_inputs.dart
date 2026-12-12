import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/select_tile.dart';
import '../../domain/entities/loan_config.dart';
import '../../domain/usecases/answer_validator.dart';

String? answerErrorText(AnswerError? e, QuestionConfig q, AppLocalizations l) => switch (e) {
  null => null,
  AnswerError.tooShort => l.errTooShort,
  AnswerError.tooLong => l.errTooLong,
  AnswerError.belowMin => l.errBelowMin(formatInr('${q.validation.min ?? 0}')),
  AnswerError.aboveMax => l.errAboveMax(formatInr('${q.validation.max ?? 0}')),
  AnswerError.invalidMobile => l.errInvalidMobile,
};

/// Free-text box (52 px, radius 14) with an optional trailing action (mic).
class TextAnswerField extends StatefulWidget {
  const TextAnswerField({
    super.key,
    required this.initial,
    required this.onChanged,
    required this.enabled,
    required this.hint,
    this.error,
    this.trailing,
    this.onFocus,
    this.multiline = true,
  });

  final String initial;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final String hint;
  final String? error;
  final Widget? trailing;
  final VoidCallback? onFocus;
  final bool multiline;

  @override
  State<TextAnswerField> createState() => TextAnswerFieldState();
}

class TextAnswerFieldState extends State<TextAnswerField> {
  late final _controller = TextEditingController(text: widget.initial);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) widget.onFocus?.call();
    });
  }

  /// Fills the field (Edit text on a spoken answer) and focuses it.
  void edit(String text) {
    _controller.text = text;
    _controller.selection = TextSelection.collapsed(offset: text.length);
    _focus.requestFocus();
    widget.onChanged(text);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: EdgeInsets.only(left: 16, right: widget.trailing == null ? 16 : 6),
          decoration: BoxDecoration(
            color: widget.enabled ? AppColors.card : AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: 1.5,
              color: widget.error != null
                  ? AppColors.error
                  : _focus.hasFocus
                  ? AppColors.primary
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  minLines: 1,
                  maxLines: widget.multiline ? 4 : 1,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppText.body(15),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onChanged: widget.onChanged,
                  onTap: () => setState(() {}),
                  onTapOutside: (_) => _focus.unfocus(),
                ),
              ),
              ?widget.trailing,
            ],
          ),
        ),
        if (widget.error != null) ...[
          const SizedBox(height: 6),
          Text(widget.error!, style: AppText.body(13, color: AppColors.error)),
        ],
      ],
    );
  }
}

class ChipsInput extends StatelessWidget {
  const ChipsInput({super.key, required this.question, required this.value, required this.onSelected, required this.enabled});

  final QuestionConfig question;
  final String? value;
  final ValueChanged<String> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in question.options)
          SelectTile(
            height: 48,
            radius: 12,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            selected: o.value == value,
            onTap: enabled ? () => onSelected(o.value) : null,
            child: Text(
              o.label.of(lang),
              style: AppText.body(15, weight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

/// Digits only; ₹ prefix for amounts, +91 for mobile numbers.
class KeypadInput extends StatelessWidget {
  const KeypadInput({
    super.key,
    required this.question,
    required this.initial,
    required this.onChanged,
    required this.enabled,
    this.error,
  });

  final QuestionConfig question;
  final String initial;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final mobile = question.validation.format == KeypadFormat.mobile;
    return _KeypadField(
      key: ValueKey(question.id),
      initial: initial,
      prefix: mobile ? '+91' : '₹',
      hint: mobile ? l.enterMobile : l.enterAmount,
      maxLength: mobile ? 10 : 9,
      showGrouping: !mobile,
      enabled: enabled,
      error: error,
      onChanged: onChanged,
    );
  }
}

class _KeypadField extends StatefulWidget {
  const _KeypadField({
    super.key,
    required this.initial,
    required this.prefix,
    required this.hint,
    required this.maxLength,
    required this.showGrouping,
    required this.enabled,
    required this.onChanged,
    this.error,
  });

  final String initial;
  final String prefix;
  final String hint;
  final int maxLength;
  final bool showGrouping;
  final bool enabled;
  final String? error;
  final ValueChanged<String> onChanged;

  @override
  State<_KeypadField> createState() => _KeypadFieldState();
}

class _KeypadFieldState extends State<_KeypadField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final digits = _controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          enabled: widget.enabled,
          autofocus: widget.enabled && digits.isEmpty,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(widget.maxLength),
          ],
          style: AppText.heading(22).copyWith(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppText.body(16, color: AppColors.placeholder),
            errorText: widget.error,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Text(widget.prefix, style: AppText.heading(22, color: AppColors.muted)),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          ),
          onChanged: (v) {
            setState(() {});
            widget.onChanged(v);
          },
        ),
        if (widget.showGrouping && inrInWords(digits).isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            '₹ ${formatInr(digits)} · ${inrInWords(digits)}',
            style: AppText.body(14, weight: FontWeight.w600, color: AppColors.muted),
          ),
        ],
      ],
    );
  }
}

/// Date (yyyy-MM-dd) or month (yyyy-MM) chosen with the platform picker.
class PickerInput extends StatelessWidget {
  const PickerInput({super.key, required this.question, required this.value, required this.onPicked, required this.enabled});

  final QuestionConfig question;
  final String? value;
  final ValueChanged<String> onPicked;
  final bool enabled;

  bool get _month => question.pickerType == PickerType.month;

  Future<void> _open(BuildContext context) async {
    final now = DateTime.now();
    DateTime yearsFromNow(int? y, DateTime fallback) =>
        y == null ? fallback : DateTime(now.year + y, now.month, now.day);
    final first = yearsFromNow(question.validation.yearsFrom, DateTime(1950));
    final last = yearsFromNow(question.validation.yearsTo, DateTime(now.year + 5));
    var initial = DateTime.tryParse(_month && value != null ? '$value-01' : value ?? '') ??
        (last.isBefore(now) ? last : now);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDate: initial,
      initialDatePickerMode: DatePickerMode.year,
      locale: Locale(context.lang),
    );
    if (picked != null) onPicked(_month ? isoMonth(picked) : isoDate(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final shown = value == null
        ? (_month ? l.pickMonth : l.pickDate)
        : (_month ? formatMonth(value!, lang) : formatDate(value!, lang));
    return SelectTile(
      height: 56,
      selected: value != null,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      onTap: enabled ? () => _open(context) : null,
      child: Row(
        children: [
          const Icon(Icons.calendar_today_outlined, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              shown,
              style: AppText.body(16, weight: FontWeight.w600, color: value == null ? AppColors.muted : AppColors.ink),
            ),
          ),
          if (value != null && enabled)
            Text(l.change, style: AppText.body(14, weight: FontWeight.w600, color: AppColors.primary)),
        ],
      ),
    );
  }
}
