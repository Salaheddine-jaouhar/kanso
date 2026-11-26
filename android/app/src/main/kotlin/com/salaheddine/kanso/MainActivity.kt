package com.salaheddine.kanso

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

// A FragmentActivity so the App lock can show Android's own biometric /
// screen-lock prompt (local_auth needs it).
class MainActivity : FlutterFragmentActivity() {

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
    }

    companion object {
        /// PBKDF2 rounds for the App lock PIN: slow enough to make guessing
        /// all 10 000 four-digit PINs from a copied file expensive.
        private const val PIN_ROUNDS = 120_000
    }
}
