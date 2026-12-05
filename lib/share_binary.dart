import 'package:flutter/foundation.dart';

import 'package:share_binary/src/filename.dart';
import 'package:share_binary/src/share_binary_platform_interface.dart';

/// A plugin that easily inter-app cooperation binary
class ShareBinary {
  const ShareBinary();

  /// Share binary data
  ///
  ///   - [bytes] is required, set binary data.
  ///   - [filename] is required, the extension is important for inter-app
  ///     cooperation. It must not be empty, `.` or `..`, must not contain
  ///     `/`, `\` or NUL, and must be at most 255 bytes in UTF-8; otherwise
  ///     the future completes with an [ArgumentError].
  ///   - [chooserTitle] is only for Android.
  ///
  /// On Android and iOS the file is written to `share_binary/` in the app's
  /// cache directory, replacing an earlier file of the same name. On the web,
  /// the file is downloaded.
  Future<void> shareBinary({
    required Uint8List bytes,
    required String filename,
    String? chooserTitle,
  }) async {
    validateFilename(filename);
    await ShareBinaryPlatform.instance.shareBinary(
      bytes: bytes,
      filename: filename,
      chooserTitle: chooserTitle,
    );
  }

  /// Share [Uri]
  ///
  ///  - [uri] is required, set [Uri] data.
  ///    It must be a URI with the necessary settings to share content.
  ///  - [chooserTitle] is only for Android.
  ///
  /// On the web, the URI is opened in a new tab.
  Future<void> shareUri({required Uri uri, String? chooserTitle}) =>
      ShareBinaryPlatform.instance.shareUri(
        uri: uri,
        chooserTitle: chooserTitle,
      );

  /// Deletes the files that earlier shares left in the cache directory.
  ///
  /// A receiving app may still be reading a file it was given, so call this
  /// when no share is in progress, such as at app start. Does nothing on the
  /// web.
  Future<void> clearCache() => ShareBinaryPlatform.instance.clearCache();
}
