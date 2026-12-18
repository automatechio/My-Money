package com.rasid.rasid

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

internal class UpdateChannel(private val activity: Activity) {
    private val checks = ReleaseChecks(activity.applicationContext)
    private var offered: ApkUpdate? = null
    private var pending = false

    fun attach(engine: FlutterEngine) {
        runCatching { checks.configure(checks.enabled) }
        MethodChannel(engine.dartExecutor.binaryMessenger, "rasid/updates")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "opened" -> {
                            val open = activity.intent.action == "com.rasid.rasid.UPDATES"
                            if (open) activity.intent.action = null
                            result.success(open)
                        }
                        "language" -> {
                            activity.getSharedPreferences("app_updates", 0).edit()
                                .putBoolean("arabic", call.arguments == true).apply()
                            result.success(null)
                        }
                        "status" -> result.success(mapOf(
                            "version" to checks.current, "enabled" to checks.enabled,
                            "allowed" to checks.allowed
                        ))
                        "setAutomatic" -> result.success(checks.configure(call.arguments == true))
                        "notifications" -> {
                            val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                                .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
                                .putExtra("app_package", activity.packageName)
                                .putExtra("app_uid", activity.applicationInfo.uid)
                            activity.startActivity(intent)
                            result.success(null)
                        }
                        "download" -> {
                            val candidate = requireNotNull(offered)
                            check(!pending)
                            if (Build.VERSION.SDK_INT >= 26 && !activity.packageManager.canRequestPackageInstalls()) {
                                if(call.arguments!=true) activity.startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    android.net.Uri.parse("package:" + activity.packageName)))
                                result.success("permission")
                                return@setMethodCallHandler
                            }
                            pending = true
                            Thread {
                                val file = runCatching { candidate.fetch(activity) }
                                activity.runOnUiThread {
                                    pending = false
                                    runCatching { candidate.install(activity, file.getOrThrow()) }
                                        .onSuccess { result.success(null) }
                                        .onFailure { result.error("install", null, null) }
                                }
                            }.start()
                        }
                        "check" -> {
                            if (pending) {
                                result.error("busy", null, null)
                                return@setMethodCallHandler
                            }
                            pending = true
                            Thread {
                                val update = runCatching { checks.check() }
                                activity.runOnUiThread {
                                    pending = false
                                    offered = checks.offer
                                    if (update.isFailure) result.error(updateErrorCode(update.exceptionOrNull()), null, null)
                                    else result.success(offered?.let { mapOf("version" to it.version, "notes" to it.notes) })
                                }
                            }.start()
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error("update", null, null)
                }
            }
    }

    companion object {
        fun askOnce(activity: Activity) {
            if (Build.VERSION.SDK_INT < 33) return
            val prefs = activity.getSharedPreferences("app_updates", 0)
            if (!prefs.getBoolean("enabled", true) || prefs.getBoolean("asked", false)) return
            prefs.edit().putBoolean("asked", true).apply()
            if (activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                android.content.pm.PackageManager.PERMISSION_GRANTED) {
                activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7164)
            }
        }
    }
}
