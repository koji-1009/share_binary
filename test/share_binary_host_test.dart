import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_binary/src/messages.g.dart';
import 'package:share_binary/src/share_binary_host.dart';

class FakeShareBinaryHostApi implements ShareBinaryHostApi {
  final calls = <List<Object?>>[];

  @override
  // ignore: non_constant_identifier_names
  BinaryMessenger? get pigeonVar_binaryMessenger => null;

  @override
  // ignore: non_constant_identifier_names
  String get pigeonVar_messageChannelSuffix => '';

  @override
  Future<void> shareBinary(
    Uint8List bytes,
    String filename,
    String? chooserTitle,
  ) async {
    calls.add(['shareBinary', bytes, filename, chooserTitle]);
  }

  @override
  Future<void> shareUri(String uri, String? chooserTitle) async {
    calls.add(['shareUri', uri, chooserTitle]);
  }

  @override
  Future<void> clearCache() async {
    calls.add(['clearCache']);
  }
}

void main() {
  late FakeShareBinaryHostApi api;
  late ShareBinaryHost host;

  setUp(() {
    api = FakeShareBinaryHostApi();
    host = ShareBinaryHost(api: api);
  });

  test('shareBinary sends the bytes and the file name', () async {
    final bytes = Uint8List.fromList([1, 2]);

    await host.shareBinary(bytes: bytes, filename: 'a.png', chooserTitle: 't');

    expect(api.calls.single, ['shareBinary', bytes, 'a.png', 't']);
  });

  test('shareUri sends the URI', () async {
    await host.shareUri(uri: Uri.parse('https://example.com'));

    expect(api.calls.single, ['shareUri', 'https://example.com', null]);
  });

  test('clearCache delegates to the host', () async {
    await host.clearCache();

    expect(api.calls.single, ['clearCache']);
  });
}
