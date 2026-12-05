import 'package:flutter/foundation.dart';

import 'package:share_binary/src/messages.g.dart';
import 'package:share_binary/src/share_binary_platform_interface.dart';

/// The Android and iOS implementation of [ShareBinaryPlatform], which hands
/// the calls to the host through [ShareBinaryHostApi].
final class ShareBinaryHost extends ShareBinaryPlatform {
  /// Constructs a ShareBinaryHost that talks to the host through [api].
  ShareBinaryHost({@visibleForTesting ShareBinaryHostApi? api})
    : _api = api ?? ShareBinaryHostApi();

  /// Registers this class as the default instance of [ShareBinaryPlatform].
  static void registerWith() {
    ShareBinaryPlatform.instance = ShareBinaryHost();
  }

  final ShareBinaryHostApi _api;

  @override
  Future<void> shareBinary({
    required Uint8List bytes,
    required String filename,
    String? chooserTitle,
  }) => _api.shareBinary(bytes, filename, chooserTitle);

  @override
  Future<void> shareUri({required Uri uri, String? chooserTitle}) =>
      _api.shareUri(uri.toString(), chooserTitle);

  @override
  Future<void> clearCache() => _api.clearCache();
}
