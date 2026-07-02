import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_colors.dart';
import '../common/shake_widget.dart';

/// Six-digit OTP input with responsive boxes, paste, and SMS autofill support.
class OtpPinField extends StatefulWidget {
  const OtpPinField({
    super.key,
    required this.onCompleted,
    this.onChanged,
    this.shakeTrigger = 0,
    this.length = 6,
  });

  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final int shakeTrigger;
  final int length;

  @override
  State<OtpPinField> createState() => _OtpPinFieldState();
}

class _OtpPinFieldState extends State<OtpPinField> {
  static const double _gap = 8;
  static const double _maxBoxWidth = 52;
  static const double _minBoxWidth = 28;
  static const double _boxAspect = 54 / 46;

  final _focusNode = FocusNode();
  final _controller = TextEditingController();
  bool _completedFired = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    _controller.addListener(_handleTextUpdate);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _controller.removeListener(_handleTextUpdate);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() => setState(() {});

  void _handleTextUpdate() {
    final digitsOnly = _controller.text.replaceAll(RegExp(r'\D'), '');
    final trimmed = digitsOnly.length > widget.length
        ? digitsOnly.substring(0, widget.length)
        : digitsOnly;

    if (trimmed != _controller.text) {
      _controller.value = TextEditingValue(
        text: trimmed,
        selection: TextSelection.collapsed(offset: trimmed.length),
      );
      return;
    }

    if (trimmed.length < widget.length) {
      _completedFired = false;
    }

    widget.onChanged?.call(trimmed);

    if (trimmed.length == widget.length && !_completedFired) {
      _completedFired = true;
      widget.onCompleted(trimmed);
    }

    setState(() {});
  }

  void _requestFocus() {
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width - 48;

        final boxWidth = _boxWidthFor(availableWidth);
        final boxHeight = boxWidth * _boxAspect;
        final text = _controller.text;
        final focusIndex = text.length.clamp(0, widget.length - 1);
        final hasFocus = _focusNode.hasFocus;

        return ShakeTrigger(
          trigger: widget.shakeTrigger,
          child: AutofillGroup(
            child: GestureDetector(
              onTap: _requestFocus,
              behavior: HitTestBehavior.deferToChild,
              child: SizedBox(
                width: availableWidth,
                height: boxHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(widget.length, (index) {
                        final char =
                            index < text.length ? text[index] : '';
                        final isFocused =
                            hasFocus && index == focusIndex && text.length < widget.length;
                        final isFilled = index < text.length;

                        return Padding(
                          padding: EdgeInsets.only(
                            left: index == 0 ? 0 : _gap,
                          ),
                          child: Semantics(
                            label: 'OTP digit ${index + 1}',
                            value: isFilled ? char : '',
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: boxWidth,
                              height: boxHeight,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isFocused
                                      ? AppColors.primary
                                      : AppColors.lightBlue,
                                  width: isFocused ? 1.5 : 1,
                                ),
                              ),
                              child: Text(
                                char,
                                style: GoogleFonts.poppins(
                                  fontSize: boxWidth * 0.48,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.dark,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    Positioned.fill(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        enableInteractiveSelection: true,
                        enableSuggestions: false,
                        autocorrect: false,
                        maxLength: widget.length,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          color: Colors.transparent,
                          fontSize: 1,
                          height: 1,
                        ),
                        cursorColor: Colors.transparent,
                        showCursor: false,
                        decoration: const InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _boxWidthFor(double availableWidth) {
    final raw =
        (availableWidth - _gap * (widget.length - 1)) / widget.length;
    return raw.clamp(_minBoxWidth, _maxBoxWidth).toDouble();
  }
}
