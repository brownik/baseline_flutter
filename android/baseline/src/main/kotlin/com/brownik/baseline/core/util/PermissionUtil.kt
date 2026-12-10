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
        // 파일 다운로드: Android 9 이하는 공용 저장소 쓰기에 WRITE 권한 필요, 10+는 MediaStore라 권한 불필요(빈 배열 → 허용)
        "storage" to when {
            Build.VERSION.SDK_INT <= Build.VERSION_CODES.P -> arrayOf(
                Manifest.permission.WRITE_EXTERNAL_STORAGE,
            )

            else -> arrayOf()
        },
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
        // 다시 물어볼지는 OS가 판단한다: 처음/두 번째 요청은 시스템 다이얼로그,
        // 영구 거부("다시 묻지 않음")는 다이얼로그 없이 즉시 거부로 결과가 온다.
        if (deniedList.isEmpty()) {
            listener.onPermissionGranted()
        } else {
            ActivityCompat.requestPermissions(
                activity,
                deniedList,
                REQUEST_PERMISSION_RESULT_CODE
            )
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