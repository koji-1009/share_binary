import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/flutter_web_plugins.dart';
import 'package:mime/mime.dart';
import 'package:share_binary/src/share_binary_platform_interface.dart';
import 'package:web/web.dart';

/// A web implementation of the ShareBinaryPlatform of the ShareBinary plugin.
///
/// Downloads the file, or opens the URI in a new tab.
final class ShareBinaryWeb extends ShareBinaryPlatform {
  /// Constructs a ShareBinaryWeb
  ShareBinaryWeb();

  static void registerWith(Registrar registrar) {
    ShareBinaryPlatform.instance = ShareBinaryWeb();
  }

  @override
  Future<void> shareBinary({
    required Uint8List bytes,
    required String filename,
    String? chooserTitle,
  }) async {
    final mimeType = lookupMimeType(filename) ?? 'application/octet-stream';
    final blob = Blob([bytes.toJS].toJS, BlobPropertyBag(type: mimeType));
    final url = URL.createObjectURL(blob);

    final anchor = HTMLAnchorElement()
      ..href = url
      ..download = filename
      ..click();

    URL.revokeObjectURL(url);
    anchor.remove();
  }

  @override
  Future<void> shareUri({required Uri uri, String? chooserTitle}) async {
    // noopener: the opened page cannot reach this page through window.opener.
    window.open(uri.toString(), '_blank', 'noopener');
  }

  @override
  Future<void> clearCache() async {
    // Nothing is cached on the web.
  }
}
