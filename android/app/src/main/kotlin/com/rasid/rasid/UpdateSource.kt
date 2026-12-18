package com.rasid.rasid

import java.net.URL
import java.net.SocketTimeoutException
import java.io.IOException
import javax.net.ssl.SSLException

internal const val REPOSITORY = "automatechio/My-Money"

internal enum class UpdateSource(val address: String) {
    MANIFEST("https://github.com/$REPOSITORY/releases/latest/download/update.json"),
    API("https://api.github.com/repos/$REPOSITORY/releases/latest");

    fun redirect(from: URL, location: String): URL {
        val next = URL(from, location)
        require(this == MANIFEST && next.protocol == "https" && next.port == -1 &&
            next.userInfo == null && next.host in setOf(
                "github.com", "release-assets.githubusercontent.com", "objects.githubusercontent.com"))
        return next
    }

    fun verifyStatus(status: Int, remaining: String?) {
        if (status == 429 || (status == 403 && remaining == "0")) throw UpdateError("rate_limit")
        if (status == 404) throw UpdateError("missing_release")
        if (status != 200) throw UpdateError("service")
    }
}

internal class UpdateError(val code: String) : Exception(code)

internal fun updateErrorCode(error: Throwable?): String = when (error) {
    is UpdateError -> error.code
    is SocketTimeoutException -> "timeout"
    is SSLException -> "secure_connection"
    is IOException -> "network"
    else -> "invalid_release"
}

// A valid response with no newer version is a success, even when the API is unavailable.
internal fun <T> checkSources(read: (UpdateSource) -> T): T = try {
    read(UpdateSource.MANIFEST)
} catch (_: Exception) {
    read(UpdateSource.API)
}
