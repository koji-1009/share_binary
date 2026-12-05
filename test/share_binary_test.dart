import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:share_binary/share_binary.dart';
import 'package:share_binary/src/share_binary_platform_interface.dart';

base class FakeShareBinaryPlatform extends ShareBinaryPlatform {
  final calls = <({String method, Map<String, Object?> args})>[];

  @override
  Future<void> shareBinary({
    required Uint8List bytes,
    required String filename,
    String? chooserTitle,
  }) async {
    calls.add((
      method: 'shareBinary',
      args: {
        'bytes': bytes,
        'filename': filename,
        'chooserTitle': chooserTitle,
      },
    ));
  }

  @override
  Future<void> shareUri({required Uri uri, String? chooserTitle}) async {
    calls.add((
      method: 'shareUri',
      args: {'uri': uri, 'chooserTitle': chooserTitle},
    ));
  }

  @override
  Future<void> clearCache() async {
    calls.add((method: 'clearCache', args: {}));
  }
}

void main() {
  final initialPlatform = ShareBinaryPlatform.instance;
  late FakeShareBinaryPlatform fakePlatform;

  test('default instance throws UnimplementedError', () {
    expect(
      () => initialPlatform.shareUri(uri: Uri.parse('https://example.com')),
      throwsUnimplementedError,
    );
  });

  group('ShareBinary', () {
    setUp(() {
      fakePlatform = FakeShareBinaryPlatform();
      ShareBinaryPlatform.instance = fakePlatform;
    });

    tearDown(() {
      ShareBinaryPlatform.instance = initialPlatform;
    });

    test('shareBinary delegates to the platform', () async {
      final bytes = Uint8List.fromList([1, 2, 3]);

      await const ShareBinary().shareBinary(
        bytes: bytes,
        filename: 'image.png',
        chooserTitle: 'Share',
      );

      final call = fakePlatform.calls.single;
      expect(call.method, 'shareBinary');
      expect(call.args, {
        'bytes': bytes,
        'filename': 'image.png',
        'chooserTitle': 'Share',
      });
    });

    test('shareUri delegates to the platform', () async {
      final uri = Uri.parse('https://example.com');

      await const ShareBinary().shareUri(uri: uri, chooserTitle: 'Open');

      final call = fakePlatform.calls.single;
      expect(call.method, 'shareUri');
      expect(call.args, {'uri': uri, 'chooserTitle': 'Open'});
    });

    test('clearCache delegates to the platform', () async {
      await const ShareBinary().clearCache();

      expect(fakePlatform.calls.single.method, 'clearCache');
    });

    for (final filename in [
      '',
      '.',
      '..',
      '../evil.png',
      'dir/file.png',
      r'dir\file.png',
      'nul\u0000.png',
      '${'a' * 252}.png',
      // 86 three-byte characters: 258 bytes.
      '${'あ' * 86}.txt',
    ]) {
      test(
        'rejects the file name ${filename.length > 20 ? '${filename.substring(0, 20)}…' : filename}',
        () async {
          await expectLater(
            const ShareBinary().shareBinary(
              bytes: Uint8List(0),
              filename: filename,
            ),
            throwsArgumentError,
          );
          expect(fakePlatform.calls, isEmpty);
        },
      );
    }

    test('accepts a 255-byte file name', () async {
      await const ShareBinary().shareBinary(
        bytes: Uint8List(0),
        filename: '${'a' * 251}.png',
      );

      expect(fakePlatform.calls, hasLength(1));
    });
  });
}
