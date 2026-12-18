package com.rasid.rasid

/** Only numeric stable tags are accepted. Compare components, never strings. */
internal object ReleaseVersion {
    private val stable = Regex("""(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)""")

    fun valid(version: String) = stable.matches(version) && version.split('.').all { it.toIntOrNull() != null }

    fun newer(candidate: String, installed: String): Boolean {
        if (!stable.matches(candidate) || !stable.matches(installed)) return false
        val parts = candidate.split('.')
        val current = installed.split('.')
        for (i in parts.indices) {
            val a = parts[i].toIntOrNull() ?: return false
            val b = current[i].toIntOrNull() ?: return false
            if (a != b) return a > b
        }
        return false
    }
}
