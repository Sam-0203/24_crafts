import 'package:flutter/material.dart';
import 'package:casting/utils/safe_area_preference.dart';

/// Custom route that automatically wraps the destination page in SafeArea
/// based on the page's SafeAreaPreference mixin.
class SafeAreaRoute<T> extends MaterialPageRoute<T> {
  SafeAreaRoute({
    required WidgetBuilder builder,
    RouteSettings? settings,
    bool maintainState = true,
    bool fullscreenDialog = false,
  }) : super(
    builder: (context) {
      final widget = builder(context);
      
      if (widget is SafeAreaPreference) {
        return SafeArea(
          top: widget.safeAreaTop,
          bottom: widget.safeAreaBottom,
          child: widget,
        );
      }
      
      return widget;
    },
    settings: settings,
    maintainState: maintainState,
    fullscreenDialog: fullscreenDialog,
  );
}
