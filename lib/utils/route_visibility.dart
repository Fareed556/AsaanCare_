import 'package:flutter/material.dart';

/// Notifies descendants when a tab or route becomes visible/hidden.
class RouteVisibilityScope extends InheritedWidget {
  const RouteVisibilityScope({
    super.key,
    required this.isVisible,
    required super.child,
  });

  final bool isVisible;

  static bool of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<RouteVisibilityScope>()
            ?.isVisible ??
        true;
  }

  @override
  bool updateShouldNotify(RouteVisibilityScope oldWidget) {
    return oldWidget.isVisible != isVisible;
  }
}

/// Pauses periodic work when the hosting tab is not visible.
mixin TabVisibilityMixin<T extends StatefulWidget> on State<T> {
  bool _isTabVisible = true;

  bool get isTabVisible => _isTabVisible;

  void onTabVisibilityChanged(bool visible);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = RouteVisibilityScope.of(context);
    if (visible != _isTabVisible) {
      _isTabVisible = visible;
      onTabVisibilityChanged(visible);
    }
  }
}
