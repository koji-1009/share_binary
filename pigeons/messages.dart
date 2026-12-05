import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut:
        'android/src/main/kotlin/com/dr1009/app/share_binary/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.dr1009.app.share_binary'),
    swiftOut: 'ios/share_binary/Sources/share_binary/Messages.g.swift',
    dartPackageName: 'share_binary',
  ),
)
@HostApi()
abstract class ShareBinaryHostApi {
  /// Writes [bytes] as [filename] into the app's cache directory, then shows
  /// the share UI for the file.
  ///
  /// Runs on the same serial background queue as [clearCache], so the file is
  /// written off the main thread, and a write and a delete from the same
  /// engine do not overlap.
  /// [chooserTitle] is used on Android.
  @asyncCallback
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  void shareBinary(Uint8List bytes, String filename, String? chooserTitle);

  /// Shows the share UI for [uri].
  ///
  /// [chooserTitle] is used on Android.
  void shareUri(String uri, String? chooserTitle);

  /// Deletes the files that [shareBinary] wrote.
  @TaskQueue(type: TaskQueueType.serialBackgroundThread)
  void clearCache();
}
