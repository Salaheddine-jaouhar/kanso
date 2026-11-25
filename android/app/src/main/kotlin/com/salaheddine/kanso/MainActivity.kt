package com.salaheddine.kanso

import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

// A FragmentActivity so the App lock can show Android's own biometric /
// screen-lock prompt (local_auth needs it).
class MainActivity : FlutterFragmentActivity() {

    // "kanso/files": saves an exported file where the user can find it
    // (M9-EXPORT). Nothing leaves the phone; this only writes a file.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // "kanso/lock": hashes Kanso's own App lock PIN (only used on phones
        // with no screen lock). Android's built-in PBKDF2: the PIN itself
        // is never stored, only this salted hash.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kanso/lock")
            .setMethodCallHandler { call, result ->
                if (call.method != "hashPin") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val pin = call.argument<String>("pin")
                val salt = call.argument<ByteArray>("salt")
                if (pin == null || salt == null) {
                    result.error("args", "pin and salt are required", null)
                    return@setMethodCallHandler
                }
                val main = Handler(Looper.getMainLooper())
                Thread {
                    val spec = PBEKeySpec(pin.toCharArray(), salt, PIN_ROUNDS, 256)
                    val hash = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                        .generateSecret(spec).encoded
                    spec.clearPassword()
                    main.post { result.success(hash) }
                }.start()
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kanso/files")
            .setMethodCallHandler { call, result ->
                if (call.method != "saveToDownloads") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val name = call.argument<String>("name")
                val mime = call.argument<String>("mime")
                val bytes = call.argument<ByteArray>("bytes")
                if (name == null || mime == null || bytes == null) {
                    result.error("args", "name, mime and bytes are required", null)
                    return@setMethodCallHandler
                }
                // Write off the main thread; answer on it.
                val main = Handler(Looper.getMainLooper())
                Thread {
                    try {
                        val path = save(name, mime, bytes)
                        main.post { result.success(path) }
                    } catch (e: Exception) {
                        main.post { result.error("save", e.message, null) }
                    }
                }.start()
            }
    }

    /// Returns the folder and file name the user will see, e.g.
    /// "Download/Kanso/kanso_2026-11.csv".
    private fun save(name: String, mime: String, bytes: ByteArray): String {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // Android 10+: the shared Downloads folder, no permission needed.
            val folder = Environment.DIRECTORY_DOWNLOADS + "/Kanso"
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, name)
                put(MediaStore.Downloads.MIME_TYPE, mime)
                put(MediaStore.Downloads.RELATIVE_PATH, folder)
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val resolver = contentResolver
            val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values)
                ?: throw IllegalStateException("insert failed")
            resolver.openOutputStream(uri)?.use { it.write(bytes) }
                ?: throw IllegalStateException("open failed")
            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            // Android renames "x.csv" to "x (1).csv" if it already exists.
            var shown = name
            resolver.query(uri, arrayOf(MediaStore.Downloads.DISPLAY_NAME), null, null, null)
                ?.use { if (it.moveToFirst()) shown = it.getString(0) }
            return "$folder/$shown"
        }
        // Android 7–9: the shared folder needs a storage permission Kanso
        // does not ask for, so the file goes into Kanso's own folder
        // (Android/data/com.salaheddine.kanso/files/Download/Kanso).
        val dir = File(getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS), "Kanso")
        dir.mkdirs()
        val file = File(dir, name)
        file.writeBytes(bytes)
        return file.absolutePath
    }

    companion object {
        /// PBKDF2 rounds for the App lock PIN: slow enough to make guessing
        /// all 10 000 four-digit PINs from a copied file expensive.
        private const val PIN_ROUNDS = 120_000
    }
}
