package com.rasid.rasid

fun main() {
    check(!ReleaseVersion.valid("1.0.999999999999999999"))
    var reads = 0
    val noUpdate = checkSources<String?> {
        reads++
        check(it == UpdateSource.MANIFEST)
        null
    }
    check(noUpdate == null && reads == 1)
    val primary = checkSources { if (it == UpdateSource.API) error("API should not run") else "1.0.9" }
    check(primary == "1.0.9")
    val fallback = checkSources {
        if (it == UpdateSource.MANIFEST) it.verifyStatus(404, null)
        it
    }
    check(fallback == UpdateSource.API)
    val failure = runCatching {
        checkSources {
            if (it == UpdateSource.MANIFEST) throw IllegalArgumentException()
            it.verifyStatus(403, "0")
        }
    }.exceptionOrNull()
    check(updateErrorCode(failure) == "rate_limit")
    check(updateErrorCode(java.net.SocketTimeoutException()) == "timeout")
    val source = UpdateSource.MANIFEST
    val base = java.net.URL(source.address)
    check(source.redirect(base, "/owner/repo").host == "github.com")
    check(source.redirect(base, "https://release-assets.githubusercontent.com/file").protocol == "https")
    for (url in listOf("http://github.com/file", "https://fake.example/file", "https://a@github.com/file")) {
        check(runCatching { source.redirect(base, url) }.isFailure)
    }
    check(ReleaseVersion.newer("1.0.10", "1.0.9"))
    check(ReleaseVersion.newer("2.0.0", "1.99.99"))
    for (bad in listOf("1.0.9", "1.0.8", "1.0.10-beta", "1.1", "01.1.1", "2.0.0/path", "v2.0.0")) {
        check(!ReleaseVersion.newer(bad, "1.0.9"))
    }
}
