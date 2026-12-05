import Flutter
import UIKit

/// Presents the share sheet for a file or a URI.
public class ShareBinaryPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    ShareBinaryHostApiSetup.setUp(
      binaryMessenger: registrar.messenger(), api: HostApi(registrar: registrar))
  }
}

/// Handles the calls from Dart.
private class HostApi: ShareBinaryHostApi {
  /// Used to resolve the view controller displaying Flutter content. Per the
  /// UIScene migration guide, the presenting view controller is reached through
  /// `registrar.viewController` rather than by scanning
  /// `UIApplication.shared.connectedScenes`.
  private let registrar: FlutterPluginRegistrar

  /// The last share sheet passed to `present`. Weak: UIKit keeps a sheet whose presentation it
  /// accepted, and releases one it refused, so a refused sheet does not block later shares.
  /// Accessed on the main thread only.
  private weak var pendingSheet: UIViewController?

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
  }

  private var shareDirectory: URL {
    FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("share_binary", isDirectory: true)
  }

  /// Called on the background task queue.
  func shareBinary(
    bytes: FlutterStandardTypedData, filename: String, chooserTitle: String?,
    completion: @escaping (Result<Void, Error>) -> Void
  ) {
    let file = shareDirectory.appendingPathComponent(filename)
    do {
      try FileManager.default.createDirectory(
        at: shareDirectory, withIntermediateDirectories: true)
      // Atomic: an app still reading an earlier file of the same name keeps reading that
      // file, and a failed write leaves no partial file.
      try bytes.data.write(to: file, options: .atomic)
    } catch {
      completion(
        .failure(
          PigeonError(code: "write_failed", message: error.localizedDescription, details: nil)))
      return
    }
    DispatchQueue.main.async {
      completion(Result { try self.showShareSheet(item: file) })
    }
  }

  func shareUri(uri: String, chooserTitle: String?) throws {
    guard let url = URL(string: uri) else {
      throw PigeonError(code: "invalid_uri", message: uri, details: nil)
    }
    try showShareSheet(item: url)
  }

  /// Called on the background task queue.
  func clearCache() throws {
    guard FileManager.default.fileExists(atPath: shareDirectory.path) else { return }
    do {
      try FileManager.default.removeItem(at: shareDirectory)
    } catch {
      throw PigeonError(code: "clear_failed", message: error.localizedDescription, details: nil)
    }
  }

  private func showShareSheet(item: URL) throws {
    guard let rootViewController = registrar.viewController else {
      throw PigeonError(
        code: "no_view_controller",
        message: "No view controller is available to present the share sheet",
        details: nil)
    }

    // UIKit refuses, without an error, to present while a presentation or a dismissal is in
    // progress, so report that instead of completing as if the sheet had appeared.
    // UIActivityViewController delays its presentation, and until it starts, no public state
    // of UIKit shows it, so the last sheet is tracked here.
    if let pendingSheet, pendingSheet.presentingViewController == nil {
      throw PigeonError(
        code: "presentation_in_progress",
        message: "The previous share sheet is still being presented",
        details: nil)
    }

    // Present above anything the Flutter view controller is already presenting.
    var presenter = rootViewController
    while let presented = presenter.presentedViewController {
      guard !presented.isBeingPresented, !presented.isBeingDismissed else {
        throw PigeonError(
          code: "presentation_in_progress",
          message: "Another view controller is being presented or dismissed",
          details: nil)
      }
      presenter = presented
    }

    let activityViewController = UIActivityViewController(
      activityItems: [item], applicationActivities: nil)
    if let popover = activityViewController.popoverPresentationController,
      let view = presenter.view
    {
      // Required on iPad: point at the bottom center of the presenting view, which is in the
      // window even when it covers the Flutter view. The anchor is kept there by constraints,
      // so the popover follows it when the view is resized, as on rotation.
      let anchorView = UIView()
      anchorView.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview(anchorView)
      NSLayoutConstraint.activate([
        anchorView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        anchorView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        anchorView.widthAnchor.constraint(equalToConstant: 0),
        anchorView.heightAnchor.constraint(equalToConstant: 0),
      ])
      popover.sourceView = anchorView
      popover.sourceRect = anchorView.bounds
      activityViewController.completionWithItemsHandler = { _, _, _, _ in
        anchorView.removeFromSuperview()
      }
    }
    pendingSheet = activityViewController
    presenter.present(activityViewController, animated: true, completion: nil)
  }
}
