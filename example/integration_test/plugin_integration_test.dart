// Integration tests run inside a full Flutter app, so they reach the host side
// of the plugin.
//
//   cd example
//   flutter test integration_test                  # Android, iOS
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/plugin_integration_test.dart -d web-server

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:share_binary/share_binary.dart';
import 'package:share_binary/src/share_binary_platform_interface.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a platform implementation is registered', (tester) async {
    // The default instance is the interface itself, which throws.
    expect(
      ShareBinaryPlatform.instance.runtimeType,
      isNot(ShareBinaryPlatform),
    );
  });

  testWidgets('clearCache completes', (tester) async {
    // The second call runs when the directory no longer exists.
    await const ShareBinary().clearCache();
    await const ShareBinary().clearCache();
  });

  testWidgets('an invalid file name is rejected', (tester) async {
    await expectLater(
      const ShareBinary().shareBinary(
        bytes: Uint8List(1),
        filename: '../escape.txt',
      ),
      throwsArgumentError,
    );
  });

  // Last, because they leave the share UI open on Android and iOS.
  testWidgets('shareBinary shows the share UI', (tester) async {
    await const ShareBinary().shareBinary(
      bytes: Uint8List.fromList([1, 2, 3]),
      filename: 'data.txt',
    );
  });

  testWidgets('iOS reports a share while the share sheet is still appearing', (
    tester,
  ) async {
    final uri = Uri.parse('https://example.com');
    // Retry until the share sheet of the previous test has appeared, which
    // shows that a sheet stops blocking shares once it is presented.
    for (var attempt = 0; ; attempt++) {
      try {
        await const ShareBinary().shareUri(uri: uri);
        break;
      } on PlatformException catch (e) {
        if (e.code != 'presentation_in_progress' || attempt == 50) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
    // The sheet just passed to UIKit has not appeared yet.
    await expectLater(
      const ShareBinary().shareUri(uri: uri),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'presentation_in_progress',
        ),
      ),
    );
  }, skip: kIsWeb || defaultTargetPlatform != TargetPlatform.iOS);
}
