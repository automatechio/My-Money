package com.rasid.rasid

import android.content.Intent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.SecureRandom
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec
import android.util.Base64

class MainActivity : FlutterFragmentActivity() {
    private var pending: MethodChannel.Result? = null
    private var backup: String? = null
    private var foreground = false
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }
    override fun onResume() {
        super.onResume()
        foreground = true
    }
    override fun onPause() {
        foreground = false
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        super.onPause()
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        UpdateChannel(this).attach(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rasid/storage")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "clearAppData" -> {
                        val manager = getSystemService(android.app.ActivityManager::class.java)
                        result.success(foreground && manager.clearApplicationUserData())
                    }
                    "allowCapture" -> {
                        val allow = call.arguments == true
                        if (allow && foreground) window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        else window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        result.success(!allow || foreground)
                    }
                    "scheduleReminders" -> result.success(ReminderJob.configure(this, call.arguments == true))
                    "databaseDirectory" -> result.success(filesDir.absolutePath)
                    "derive" -> {
                        val pin = call.argument<String>("pin")!!.toCharArray()
                        val salt = call.argument<String>("salt") ?: Base64.encodeToString(ByteArray(24).also { SecureRandom().nextBytes(it) }, Base64.NO_WRAP)
                        Thread {
                            try {
                                val spec = PBEKeySpec(pin, Base64.decode(salt, Base64.NO_WRAP), 600000, 256)
                                val hash = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA1").generateSecret(spec).encoded
                                spec.clearPassword()
                                runOnUiThread { result.success(salt + ":" + Base64.encodeToString(hash, Base64.NO_WRAP)) }
                            } catch (_: Exception) { runOnUiThread { result.error("key", null, null) } }
                            finally { pin.fill(' ') }
                        }.start()
                    }
                    "export", "import" -> {
                        if (pending != null) { result.error("busy",null,null); return@setMethodCallHandler }
                        backup = call.arguments as? String
                        pending = result
                        val intent = Intent(if (backup == null) Intent.ACTION_OPEN_DOCUMENT else Intent.ACTION_CREATE_DOCUMENT)
                        intent.addCategory(Intent.CATEGORY_OPENABLE)
                        intent.type = if (backup == null) "*/*" else "application/json"
                        if (backup != null) intent.putExtra(Intent.EXTRA_TITLE, "rasid-backup.json")
                        try { startActivityForResult(intent, 418) }
                        catch (_: Exception) { pending = null; backup = null; result.error("file",null,null) }
                    }
                    else -> result.notImplemented()
                }
            }
    }
    override fun onPostResume() {
        super.onPostResume()
        UpdateChannel.askOnce(this)
    }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode,resultCode,data)
        if (requestCode != 418) return
        val result = pending ?: return
        val text = backup
        backup = null
        pending = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) { result.success(null); return }
        Thread {
            try {
                val reply = if (text != null) {
                    requireNotNull(contentResolver.openOutputStream(uri, "wt")).bufferedWriter().use { it.write(text) }
                    "ok"
                } else {
                    requireNotNull(contentResolver.openInputStream(uri)).bufferedReader().use { reader ->
                        val out = StringBuilder()
                        val buffer = CharArray(8192)
                        while (true) {
                            val n = reader.read(buffer)
                            if (n < 0) break
                            require(out.length + n <= 32000000)
                            out.append(buffer,0,n)
                        }
                        out.toString()
                    }
                }
                runOnUiThread { result.success(reply) }
            } catch (_: Exception) { runOnUiThread { result.error("file",null,null) } }
        }.start()
    }
}
