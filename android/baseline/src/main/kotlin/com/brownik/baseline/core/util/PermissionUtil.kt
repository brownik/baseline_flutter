package com.brownik.baseline.core.util

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.brownik.baseline.core.util.listener.PermissionResultListener
import kotlin.text.get

object PermissionUtil {
    const val REQUEST_PERMISSION_RESULT_CODE = 10000

    private var permissionResultListener: PermissionResultListener? = null

    private val permissionNameMap = mapOf(
        "notification" to when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> arrayOf(
                Manifest.permission.POST_NOTIFICATIONS,
            )

            else -> arrayOf()
        },
        "camera" to when {
            Build.VERSION.SDK_INT <= Build.VERSION_CODES.P ->
                arrayOf(
                    Manifest.permission.CAMERA,
                    Manifest.permission.WRITE_EXTERNAL_STORAGE,
                )

            else -> arrayOf(
                Manifest.permission.CAMERA,
            )
        },
        "gallery" to when {
            Build.VERSION.SDK_INT <= Build.VERSION_CODES.R -> arrayOf(
                Manifest.permission.READ_EXTERNAL_STORAGE,
            )

            else -> arrayOf()
        },
        // Android 12(API 31)+는 FINE만 단독 요청하면 시스템이 요청을 무시한다. COARSE와 함께 요청한다.
        "location" to arrayOf(
            Manifest.permission.ACCESS_FINE_LOCATION,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        ),
        "bluetooth" to when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> arrayOf(
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_CONNECT,
                Manifest.permission.NEARBY_WIFI_DEVICES,
            )

            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> arrayOf(
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_CONNECT,
            )

            else -> arrayOf(
                Manifest.permission.BLUETOOTH,
                Manifest.permission.BLUETOOTH_ADMIN,
                Manifest.permission.ACCESS_FINE_LOCATION,
            )
        }
    )

    fun checkPermission(
        activity: Activity,
        permissionNames: Array<String>,
        listener: PermissionResultListener,
    ) {
        permissionResultListener = listener
        val permissions = getPermissions(permissionNames)
        val deniedList = checkPermissions(activity, permissions)
        val requestBefore = checkRequestBefore(permissionNames)
        when {
            deniedList.isEmpty() -> {
                listener.onPermissionGranted()
            }

            requestBefore.isEmpty() -> {
                permissionNames.forEach {
                    PreferencesUtil.put(it, true)
                }
                ActivityCompat.requestPermissions(
                    activity,
                    deniedList,
                    REQUEST_PERMISSION_RESULT_CODE
                )
            }

            else -> {
                val deniedNames = mutableSetOf<String>()
                deniedList.forEach {
                    findPermissionName(it)?.let { name ->
                        deniedNames.add(name)
                    }
                }
                listener.onPermissionDenied(deniedNames.toList())
            }
        }
    }

    private fun checkPermissions(
        activity: Activity,
        permissions: Array<String>
    ): Array<String> {
        val deniedList = mutableListOf<String>()
        permissions.forEach { permission ->
            if (ContextCompat.checkSelfPermission(
                    activity,
                    permission
                ) != PackageManager.PERMISSION_GRANTED
            ) {
                deniedList.add(permission)
                return@forEach
            }
        }
        return deniedList.toTypedArray()
    }

    private fun checkRequestBefore(permissionNames: Array<String>): List<String> {
        val requestBefore = mutableListOf<String>()
        permissionNames.forEach { name ->
            if (PreferencesUtil.get(name, false)) {
                requestBefore.add(name)
            }
        }
        return requestBefore
    }

    private fun getPermissions(permissionNames: Array<String>): Array<String> {
        val permissions = mutableListOf<String>()
        permissionNames.forEach { permission ->
            permissionNameMap[permission]?.let {
                permissions.addAll(it)
            }
        }
        return permissions.toTypedArray()
    }

    fun findPermissionName(permission: String): String? {
        return permissionNameMap.entries.firstOrNull { (_, value) ->
            value.contains(permission)
        }?.key
    }
}