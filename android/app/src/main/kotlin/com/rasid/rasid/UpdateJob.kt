package com.rasid.rasid

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.NotificationCompat
import org.json.JSONObject
import java.net.URL
import javax.net.ssl.HttpsURLConnection

private const val CHANNEL = "app_updates"
private const val JOB_ID = 7164
private const val HOUR = 60L * 60 * 1000

internal class ReleaseChecks(private val context: Context) {
    private val prefs = context.getSharedPreferences(CHANNEL, Context.MODE_PRIVATE)
    private val scheduler = context.getSystemService(JobScheduler::class.java)
    private val notifications = context.getSystemService(NotificationManager::class.java)
    private val info = context.packageManager.getPackageInfo(context.packageName, 0)
    val current = requireNotNull(info.versionName)
    val enabled get() = prefs.getBoolean("enabled", true)
    val allowed get() = notifications.areNotificationsEnabled() &&
        (Build.VERSION.SDK_INT < 26 ||
            notifications.getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE)

    fun configure(on: Boolean): Boolean {
        if (!on) {
            scheduler.cancel(JOB_ID)
            notifications.cancel(JOB_ID)
        } else if (scheduler.getPendingJob(JOB_ID) == null) {
            val request = JobInfo.Builder(JOB_ID, ComponentName(context, UpdateJob::class.java))
                .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                .setPeriodic(HOUR)
                .setPersisted(true)
                .build()
            if (scheduler.schedule(request) != JobScheduler.RESULT_SUCCESS) return false
        }
        prefs.edit().putBoolean("enabled", on).apply()
        return true
    }

    // Only the public release endpoint is contacted. No ledger, ID or auth token.
    var offer: ApkUpdate? = null
    fun check(): String? {
        offer = null
        offer = checkSources { source -> parse(read(source), source) }
        return offer?.version
    }

    private fun read(source: UpdateSource): JSONObject {
        var target = URL(source.address)
        for (attempt in 0..3) {
            val connection = target.openConnection() as HttpsURLConnection
            try {
                connection.instanceFollowRedirects = false
                connection.useCaches = false
                connection.connectTimeout = 8000
                connection.readTimeout = 10000
                if (source == UpdateSource.API) {
                    connection.setRequestProperty("Accept", "application/vnd.github+json")
                }
                connection.setRequestProperty("User-Agent", "Rasidy-Android")
                val status = connection.responseCode
                if (status in listOf(301,302,303,307,308)) {
                    target = source.redirect(target, requireNotNull(connection.getHeaderField("Location")))
                    continue
                }
                source.verifyStatus(status, connection.getHeaderField("X-RateLimit-Remaining"))
                val text = connection.inputStream.bufferedReader().use { reader ->
                    val result = StringBuilder()
                    val buf = CharArray(4096)
                    while (true) {
                        val n = reader.read(buf)
                        if (n < 0) break
                        require(result.length + n <= 1024 * 1024)
                        result.append(buf, 0, n)
                    }
                    result.toString()
                }
                return JSONObject(text)
            } finally {
                connection.disconnect()
            }
        }
        throw UpdateError("service")
    }

    private fun parse(data: JSONObject, source: UpdateSource): ApkUpdate? {
        if (source == UpdateSource.MANIFEST) require(data.getInt("schema") == 1)
        require(!data.getBoolean("draft") && !data.getBoolean("prerelease"))
        val tag = data.getString("tag_name")
        require(tag.startsWith("v"))
        val version = tag.substring(1)
        require(ReleaseVersion.valid(version))
        if (!ReleaseVersion.newer(version, current)) return null
        val assets = data.getJSONArray("assets")
        val available = (0 until assets.length()).map { assets.getJSONObject(it) }
            .filter { it.optString("state") == "uploaded" }
            .associateBy { it.getString("browser_download_url") }
        val url = listOf(download(version, "Rasidy"), download(version, "Rasid"), download(version, null))
            .firstOrNull { it in available } ?: throw UpdateError("missing_apk")
        val asset = available.getValue(url)
        val size = asset.getLong("size")
        val hash = asset.getString("digest")
        require(size in 1..150_000_000L && hash.matches(Regex("sha256:[a-f0-9]{64}")))
        return ApkUpdate(version, url, data.optString("body").substringBefore("Android · Rasidy").substringBefore("Android · Rasīd").trim().take(4000),
            size, hash)
    }

    @Suppress("DEPRECATION")
    private fun download(version: String, brand: String?): String {
        require(ReleaseVersion.newer(version, current))
        val abi = when (info.versionCode / 1000) {
            1 -> "armeabi-v7a"
            2 -> "arm64-v8a"
            4 -> "x86_64"
            else -> Build.SUPPORTED_ABIS.first()
        }
        val name = if (brand != null) "$brand-$version-Android-$abi.apk" else "app-$abi-release.apk"
        return "https://github.com/$REPOSITORY/releases/download/v$version/$name"
    }

    private fun intent() = Intent(context, MainActivity::class.java).setAction("com.rasid.rasid.UPDATES").addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)

    fun announce(version: String) {
        if (!enabled || !allowed || prefs.getString("notified", null) == version) return
        val config = android.content.res.Configuration(context.resources.configuration)
        config.setLocale(if (prefs.getBoolean("arabic", false)) java.util.Locale("ar") else java.util.Locale.ENGLISH)
        val localized = context.createConfigurationContext(config)
        if (Build.VERSION.SDK_INT >= 26) {
            notifications.createNotificationChannel(
                NotificationChannel(CHANNEL, localized.getString(R.string.update_channel), NotificationManager.IMPORTANCE_DEFAULT)
            )
        }
        val action = PendingIntent.getActivity(context, JOB_ID, intent(),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val message = NotificationCompat.Builder(context, CHANNEL)
            .setContentTitle(localized.getString(R.string.update_available, version))
            .setContentText(localized.getString(R.string.update_action))
            .setSmallIcon(R.drawable.rasid_notification)
            .setAutoCancel(true).setContentIntent(action).build()
        if (enabled && allowed) {
            notifications.notify(JOB_ID, message)
            prefs.edit().putString("notified", version).apply()
        }
    }
}

class UpdateJob : JobService() {
    private var worker: Thread? = null
    override fun onStartJob(params: JobParameters): Boolean {
        val checks = ReleaseChecks(applicationContext)
        if (!checks.enabled || !checks.allowed) return false
        worker = Thread {
            val task = Thread.currentThread()
            val version = runCatching { checks.check() }.getOrNull()
            Handler(Looper.getMainLooper()).post {
                if (worker === task) {
                    worker = null
                    if (version != null) runCatching { checks.announce(version) }
                    jobFinished(params, false)
                }
            }
        }.also { it.start() }
        return true
    }

    override fun onStopJob(params: JobParameters): Boolean {
        worker?.interrupt()
        worker = null
        return false
    }
}
