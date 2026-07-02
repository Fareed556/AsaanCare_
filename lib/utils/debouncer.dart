import 'dart:async';

import 'package:flutter/foundation.dart';

/// Debounces rapid callbacks (e.g. search input) to reduce rebuilds.
class Debouncer {
  Debouncer({this.duration = const Duration(milliseconds: 300)});

  final Duration duration;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
