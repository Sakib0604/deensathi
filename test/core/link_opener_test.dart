import 'package:deensathi/core/platform/links/link_opener.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only https links are opened', () async {
    const opener = UrlLauncherLinkOpener();
    expect(await opener.open('javascript:alert(1)'), isFalse);
    expect(await opener.open('http://example.com'), isFalse);
    expect(await opener.open('not a url'), isFalse);
  });
}
