import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class OtpInputField extends StatefulWidget {
  final int length;
  final ValueChanged<String> onCompleted;
  final ValueChanged<String>? onChanged;
  final bool hasError;
  final bool enabled;

  const OtpInputField({
    super.key,
    this.length = 6,
    required this.onCompleted,
    this.onChanged,
    this.hasError = false,
    this.enabled = true,
  });

  @override
  State<OtpInputField> createState() => OtpInputFieldState();
}

class OtpInputFieldState extends State<OtpInputField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _textFieldFocusNodes;
  late final List<FocusNode> _keyboardFocusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.length,
      (_) => TextEditingController(),
    );
    _textFieldFocusNodes = List.generate(
      widget.length,
      (index) => FocusNode()
        ..addListener(() {
          if (mounted) setState(() {});
        }),
    );
    _keyboardFocusNodes = List.generate(
      widget.length,
      (_) => FocusNode(skipTraversal: true),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _textFieldFocusNodes) {
      f.dispose();
    }
    for (final f in _keyboardFocusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get otpValue => _controllers.map((c) => c.text).join();

  void clear() {
    for (final c in _controllers) {
      c.clear();
    }
    if (_textFieldFocusNodes.isNotEmpty && mounted) {
      _textFieldFocusNodes.first.requestFocus();
    }
    widget.onChanged?.call('');
  }

  void _handlePaste(String rawText) {
    final digits = rawText.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return;

    final fillCount =
        digits.length > widget.length ? widget.length : digits.length;

    for (var i = 0; i < widget.length; i++) {
      _controllers[i].text = i < fillCount ? digits[i] : '';
    }

    final code = otpValue;
    widget.onChanged?.call(code);

    if (code.length == widget.length) {
      FocusScope.of(context).unfocus();
      widget.onCompleted(code);
    } else if (fillCount < widget.length) {
      _textFieldFocusNodes[fillCount].requestFocus();
    }
    setState(() {});
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      _handlePaste(value);
      return;
    }

    if (value.isNotEmpty) {
      if (index < widget.length - 1) {
        _textFieldFocusNodes[index + 1].requestFocus();
      } else {
        _textFieldFocusNodes[index].unfocus();
      }
    }

    final current = otpValue;
    widget.onChanged?.call(current);
    setState(() {});

    if (current.length == widget.length) {
      widget.onCompleted(current);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final spacing = totalWidth > 360 ? 10.0 : 6.0;
        final boxWidth =
            ((totalWidth - spacing * (widget.length - 1)) / widget.length)
                .clamp(40.0, 54.0);
        final boxHeight = boxWidth * 1.22;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.length, (index) {
            final isFocused = _textFieldFocusNodes[index].hasFocus;
            final hasValue = _controllers[index].text.isNotEmpty;

            final Color borderColor;
            if (widget.hasError) {
              borderColor = colorScheme.error;
            } else if (isFocused) {
              borderColor = colorScheme.primary;
            } else if (hasValue) {
              borderColor = colorScheme.onSurface.withValues(alpha: 0.7);
            } else {
              borderColor = colorScheme.outline;
            }

            return AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              margin: EdgeInsets.only(
                right: index == widget.length - 1 ? 0 : spacing,
              ),
              width: boxWidth,
              height: boxHeight,
              decoration: BoxDecoration(
                color: widget.enabled
                    ? colorScheme.surface
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: borderColor,
                  width: isFocused || widget.hasError ? 2.0 : 1.2,
                ),
                boxShadow: isFocused
                    ? [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.16),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: KeyboardListener(
                  focusNode: _keyboardFocusNodes[index],
                  onKeyEvent: (event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.backspace) {
                      if (_controllers[index].text.isEmpty && index > 0) {
                        _controllers[index - 1].clear();
                        _textFieldFocusNodes[index - 1].requestFocus();
                        widget.onChanged?.call(otpValue);
                        setState(() {});
                      }
                    }
                  },
                  child: TextField(
                    controller: _controllers[index],
                    focusNode: _textFieldFocusNodes[index],
                    enabled: widget.enabled,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    autofillHints: index == 0
                        ? const [AutofillHints.oneTimeCode]
                        : null,
                    textInputAction: index == widget.length - 1
                        ? TextInputAction.done
                        : TextInputAction.next,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: widget.hasError
                          ? colorScheme.error
                          : colorScheme.onSurface,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      filled: false,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                    ),
                    onChanged: (val) => _onDigitChanged(index, val),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
