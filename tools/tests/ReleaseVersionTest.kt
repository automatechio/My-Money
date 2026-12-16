package com.rasid.rasid

fun main() {
    check(ReleaseVersion.newer("1.0.10", "1.0.9"))
    check(ReleaseVersion.newer("2.0.0", "1.99.99"))
    for (bad in listOf("1.0.9", "1.0.8", "1.0.10-beta", "1.1", "01.1.1", "2.0.0/path", "v2.0.0")) {
        check(!ReleaseVersion.newer(bad, "1.0.9"))
    }
}
