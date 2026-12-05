import 'package:flutter/foundation.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// The interface that platform implementations of share_binary extend.
base class ShareBinaryPlatform extends PlatformInterface {
  /// Constructs a ShareBinaryPlatform.
  ShareBinaryPlatform() : super(token: _token);

  static final Object _token = Object();

  static ShareBinaryPlatform _instance = ShareBinaryPlatform();

  /// The default instance of [ShareBinaryPlatform] to use.
  ///
  /// Each supported platform replaces it when it registers itself; the
  /// default throws [UnimplementedError].
  static ShareBinaryPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [ShareBinaryPlatform] when
  /// they register themselves.
  static set instance(ShareBinaryPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Shares [bytes] as a file named [filename], which is already validated.
  ///
  /// See `ShareBinary.shareBinary` for the parameters.
  Future<void> shareBinary({
    required Uint8List bytes,
    required String filename,
    String? chooserTitle,
  }) {
    throw UnimplementedError('shareBinary() has not been implemented.');
  }

  /// Shares [uri].
  ///
  /// See `ShareBinary.shareUri` for the parameters.
  Future<void> shareUri({required Uri uri, String? chooserTitle}) {
    throw UnimplementedError('shareUri() has not been implemented.');
  }

  /// Deletes the files that earlier shares left in the cache.
  Future<void> clearCache() {
    throw UnimplementedError('clearCache() has not been implemented.');
  }
}
