import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;

Future<void> loadGoogleMapsScript(String apiKey) async {
  if (apiKey.isEmpty || apiKey == 'YOUR_KEY_HERE') return;

  if (_isGoogleMapsReady()) return;

  final existing = html.document.querySelector('script[data-asaancare-maps]');
  if (existing != null) {
    await _waitForGoogleMaps();
    return;
  }

  final completer = Completer<void>();
  final script = html.ScriptElement()
    ..src = 'https://maps.googleapis.com/maps/api/js?key=$apiKey'
    ..async = true
    ..defer = true
    ..setAttribute('data-asaancare-maps', 'true');

  script.onLoad.listen((_) {
    if (!completer.isCompleted) completer.complete();
  });
  script.onError.listen((_) {
    if (!completer.isCompleted) {
      completer.completeError(StateError('Google Maps script failed to load'));
    }
  });

  html.document.head?.append(script);
  await completer.future.timeout(
    const Duration(seconds: 20),
    onTimeout: () => throw TimeoutException('Google Maps script load timed out'),
  );
}

bool _isGoogleMapsReady() {
  final google = js.context['google'];
  if (google == null) return false;
  return google['maps'] != null;
}

Future<void> _waitForGoogleMaps() async {
  const attempts = 40;
  for (var i = 0; i < attempts; i++) {
    if (_isGoogleMapsReady()) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
