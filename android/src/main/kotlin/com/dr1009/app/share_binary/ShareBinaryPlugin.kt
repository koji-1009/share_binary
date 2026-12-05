package com.dr1009.app.share_binary

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import java.io.File
import java.io.IOException

/** Shows the Android chooser for a file or a URI with `Intent.ACTION_VIEW`. */
class ShareBinaryPlugin : FlutterPlugin, ActivityAware {
    private var activity: Activity? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ShareBinaryHostApi.setUp(binding.binaryMessenger, HostApi(binding.applicationContext))
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        ShareBinaryHostApi.setUp(binding.binaryMessenger, null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity()
    }

    /** Handles the calls from Dart. Kept out of the plugin's public members. */
    private inner class HostApi(private val context: Context) : ShareBinaryHostApi {
        /** Must match `res/xml/share_binary_file_paths.xml`. */
        private val shareDirectory = File(context.cacheDir, "share_binary")

        private val mainHandler = Handler(Looper.getMainLooper())

        /** Called on the background task queue. */
        override fun shareBinary(
            bytes: ByteArray,
            filename: String,
            chooserTitle: String?,
            callback: (Result<Unit>) -> Unit,
        ) {
            val uri = try {
                shareDirectory.mkdirs()
                // Written beside the target and renamed over it, so an app still reading an
                // earlier file of the same name keeps reading that file, and a failed write
                // leaves no partial file.
                val file = File(shareDirectory, filename)
                val temp = File.createTempFile("write", null, shareDirectory)
                try {
                    temp.writeBytes(bytes)
                    if (!temp.renameTo(file)) throw IOException("Cannot rename to $file")
                } finally {
                    temp.delete()
                }
                FileProvider.getUriForFile(
                    /* context = */ context,
                    /* authority = */ "${context.packageName}.share_binary.provider",
                    /* file = */ file,
                )
            } catch (e: Exception) {
                callback(Result.failure(FlutterError("write_failed", e.message)))
                return
            }
            mainHandler.post {
                // Intent.createChooser copies the URI into the chooser's ClipData together with
                // this grant, so the chosen app can read it.
                val target = Intent(Intent.ACTION_VIEW)
                    .setData(uri)
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                callback(runCatching { startChooser(target, chooserTitle) })
            }
        }

        override fun shareUri(uri: String, chooserTitle: String?) {
            // The grant lets the chosen app read a content URI of this app's own providers.
            startChooser(
                Intent(Intent.ACTION_VIEW, Uri.parse(uri))
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
                chooserTitle,
            )
        }

        /** Called on the background task queue. */
        override fun clearCache() {
            // True also when the directory does not exist.
            if (!shareDirectory.deleteRecursively()) {
                throw FlutterError("clear_failed", "Cannot delete $shareDirectory")
            }
        }

        private fun startChooser(target: Intent, chooserTitle: String?) {
            val activity = activity ?: throw FlutterError("no_activity", "No foreground activity")
            // Opens the chosen app in its own task, not on top of this app's task.
            target.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            activity.startActivity(Intent.createChooser(target, chooserTitle))
        }
    }
}
