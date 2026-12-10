package com.brownik.baseline.core.util

import android.content.SharedPreferences
import androidx.core.content.edit

object PreferencesUtil {
    private var sharedPreferences: SharedPreferences? = null

    fun init(sharedPreferences: SharedPreferences) {
        PreferencesUtil.sharedPreferences = sharedPreferences
    }

    fun get(key: String, default: Boolean): Boolean =
        sharedPreferences?.getBoolean(key, default) ?: default

    fun get(key: String, default: Int): Int =
        sharedPreferences?.getInt(key, default) ?: default

    fun get(key: String, default: Float): Float =
        sharedPreferences?.getFloat(key, default) ?: default

    fun get(key: String, default: Long): Long =
        sharedPreferences?.getLong(key, default) ?: default

    fun get(key: String, default: String = ""): String =
        sharedPreferences?.getString(key, default) ?: default

    fun get(key: String, default: Set<String> = setOf()): Set<String> =
        sharedPreferences?.getStringSet(key, default) ?: default

    fun put(key: String, value: Boolean) =
        sharedPreferences?.edit {
            putBoolean(key, value)
        }

    fun put(key: String, value: Int): Boolean =
        sharedPreferences?.edit()?.putInt(key, value)?.commit() ?: false

    fun put(key: String, value: Float): Boolean =
        sharedPreferences?.edit()?.putFloat(key, value)?.commit() ?: false

    fun put(key: String, value: Long): Boolean =
        sharedPreferences?.edit()?.putLong(key, value)?.commit() ?: false

    fun put(key: String, value: String): Boolean =
        sharedPreferences?.edit()?.putString(key, value)?.commit() ?: false

    fun put(key: String, value: Set<String>): Boolean =
        sharedPreferences?.edit()?.putStringSet(key, value)?.commit() ?: false
}