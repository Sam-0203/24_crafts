import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GlobalKeyboardDoneOverlay extends StatefulWidget {
  const GlobalKeyboardDoneOverlay({super.key, required this.child});

  final Widget child;

  @override
  State<GlobalKeyboardDoneOverlay> createState() =>
      _GlobalKeyboardDoneOverlayState();
}

class _GlobalKeyboardDoneOverlayState extends State<GlobalKeyboardDoneOverlay> {
  bool _hasEditableFocus = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChange);
    _onFocusChange();
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    final focusedWidget = focusContext?.widget;
    final hasEditableFocus =
        focusedWidget is EditableText && !focusedWidget.readOnly;

    if (_hasEditableFocus != hasEditableFocus && mounted) {
      setState(() {
        _hasEditableFocus = hasEditableFocus;
      });
    }
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets;
    final keyboardVisible = insets.bottom > 0;
    final showDone = keyboardVisible && _hasEditableFocus;

    return Stack(
      children: [
        widget.child,
        if (showDone)
          Positioned(
            left: 0,
            right: 0,
            bottom: insets.bottom,
            child: Material(
              color: const Color(0xFFF2F2F7),
              elevation: 4,
              child: SafeArea(
                top: false,
                bottom: false,
                child: SizedBox(
                  height: 44,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _dismissKeyboard,
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
