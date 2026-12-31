{{flutter_js}}
{{flutter_build_config}}

// Without Flutter's own service worker: it reloads open windows after the
// first load. The web app's offline copy is tool/web/sw.js.
_flutter.loader.load();
