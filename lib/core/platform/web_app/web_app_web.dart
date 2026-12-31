import 'dart:js_interop';

@JS('matchMedia')
external _MediaQueryList _matchMedia(String query);

extension type _MediaQueryList(JSObject _) implements JSObject {
  external bool get matches;
}

/// Opened from the home screen, not in a browser tab.
bool isOnHomeScreen() => _matchMedia('(display-mode: standalone)').matches;
