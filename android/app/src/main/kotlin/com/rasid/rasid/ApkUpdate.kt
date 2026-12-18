package com.rasid.rasid

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import androidx.core.content.FileProvider
import java.io.File
import java.net.URL
import java.security.MessageDigest
import javax.net.ssl.HttpsURLConnection

data class ApkUpdate(val version: String, val url: String, val notes: String, val size: Long, val hash: String) {
    fun fetch(activity: Activity): File {
        require(size in 1..150_000_000L && hash.matches(Regex("sha256:[a-f0-9]{64}")))
        val dir = File(activity.cacheDir, "updates").apply { mkdirs() }
        val file = File.createTempFile("Rasidy-$version-", ".apk", dir)
        try {
            val digest = MessageDigest.getInstance("SHA-256")
            var target = URL(url)
            for (attempt in 0..3) {
                require(target.protocol == "https" && target.port == -1 && target.userInfo == null &&
                    target.host in setOf("github.com","release-assets.githubusercontent.com","objects.githubusercontent.com"))
                val conn = target.openConnection() as HttpsURLConnection
                try {
                    conn.instanceFollowRedirects = false
                    conn.connectTimeout = 15000
                    conn.readTimeout = 30000
                    if (conn.responseCode in listOf(301,302,303,307,308)) {
                        target = URL(target, requireNotNull(conn.getHeaderField("Location")))
                        continue
                    }
                    check(conn.responseCode == 200)
                    conn.inputStream.use { input ->
                        file.outputStream().use { output ->
                            val bytes = ByteArray(65536)
                            var total = 0L
                            while (true) {
                                val n = input.read(bytes)
                                if (n < 0) break
                                total += n
                                check(total <= size)
                                digest.update(bytes, 0, n)
                                output.write(bytes, 0, n)
                            }
                            check(total == size)
                        }
                    }
                    check("sha256:" + digest.digest().joinToString("") { "%02x".format(it) } == hash)
                    verify(activity, file)
                    return file
                } finally { conn.disconnect() }
            }
            error("Invalid redirect")
        } catch (e: Exception) {
            file.delete()
            throw e
        }
    }

    @Suppress("DEPRECATION")
    private fun verify(activity: Activity, file: File) {
        val pm = activity.packageManager
        val installed = pm.getPackageInfo(activity.packageName, PackageManager.GET_SIGNATURES)
        val candidate = requireNotNull(pm.getPackageArchiveInfo(file.absolutePath, PackageManager.GET_SIGNATURES))
        check(candidate.packageName == installed.packageName && candidate.versionName == version)
        check(candidate.versionCode > installed.versionCode)
        val signatures = requireNotNull(installed.signatures)
        check(signatures.isNotEmpty() && signatures.contentEquals(candidate.signatures))
    }

    fun install(activity: Activity, file: File) {
        val uri = FileProvider.getUriForFile(activity, activity.packageName + ".updates", file)
        activity.startActivity(Intent(Intent.ACTION_VIEW)
            .setDataAndType(uri, "application/vnd.android.package-archive")
            .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
    }
}
