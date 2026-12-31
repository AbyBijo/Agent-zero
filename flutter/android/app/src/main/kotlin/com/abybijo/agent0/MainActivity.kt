package com.abybijo.agent0

import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Agent-0 platform channel `agent0/platform`. The app holds zero
 * permissions; everything here works within that guarantee:
 * - getFilesDir: app-private files directory (state storage)
 * - openUrl: hand an https/mailto link to the system browser/mail
 *   app. The app itself has no INTERNET permission and fetches
 *   nothing; the user's chosen app does the opening.
 *
 * Later slices add certificate save/share and the one-time native
 * DataStore progress read for update-in-place migration.
 */
class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, "agent0/platform"
        )
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getFilesDir" -> result.success(filesDir.absolutePath)
                "openUrl" -> {
                    val url = call.argument<String>("url")
                    if (url.isNullOrBlank()) {
                        result.error("bad_url", "Missing url", null)
                    } else {
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error(
                                "open_failed",
                                e.message ?: "No app can open this link",
                                null
                            )
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
