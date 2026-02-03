package com.brownik.baseline.channel

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import androidx.core.net.toUri
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import com.brownik.baseline.R
import com.brownik.baseline.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.model.common.LinkData
import com.brownik.baseline.model.common.channel.ChannelReceiveData
import com.brownik.baseline.model.common.`package`.PackageInfoData
import com.brownik.baseline.model.common.permission.RequestPermissionData
import com.brownik.baseline.model.common.permission.ResultPermissionData
import com.brownik.baseline.model.common.preferences.PreferencesData
import com.brownik.baseline.util.PermissionUtil
import com.brownik.baseline.util.PreferencesUtil
import com.brownik.baseline.util.extension.decodeFromString
import com.brownik.baseline.util.extension.deserialization
import com.brownik.baseline.util.extension.encodeToJsonElement
import com.brownik.baseline.util.listener.PermissionResultListener

class CommonChannel(
    private val activity: Activity,
    flutterEngine: FlutterEngine
) : BaseBasicMessageChannel(flutterEngine, activity, "COMMON_CHANNEL"), PermissionResultListener {

    override val messageHandler = MessageHandler { message, reply ->
        this.reply = reply
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "getPackageInfo" -> {
                    handleGetPackageInfo()
                }

                "requestPermission" -> {
                    val permissionData = data.data!!.deserialization<RequestPermissionData>()
                    PermissionUtil.checkPermission(
                        activity = activity,
                        permissionNames = permissionData.permissionNames.toTypedArray(),
                        listener = this,
                    )
                }

                "openSettings" -> {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        this.data = Uri.fromParts("package", activity.packageName, null)
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    activity.startActivity(intent)
                }

                "openExternalLink" -> {
                    val linkData = data.data!!.deserialization<LinkData>()
                    val intent = Intent(Intent.ACTION_VIEW).setData(linkData.url.toUri())
                    activity.startActivity(intent)
                }

                "putPreferences" -> {
                    handlePutPreferences(data)
                }

                "getPreferences" -> {
                    handleGetPreferences(data)
                }
            }
        } catch (e: Exception) {
            onError()
        }
    }

    init {
        setupMessageHandler()
    }

    private fun handlePutPreferences(data: ChannelReceiveData) {
        val prefData = data.data!!.deserialization<PreferencesData>()
        val result = PreferencesUtil.put(
            key = prefData.key,
            value = prefData.value.toString()
        )
        if (result) onSuccess() else onError(error = R.string.preferencesError)
    }

    private fun handleGetPreferences(data: ChannelReceiveData) {
        val prefData = data.data!!.deserialization<PreferencesData>()
        val value = PreferencesUtil.get(
            key = prefData.key,
            default = prefData.defaultValue.toString()
        ).replace("\"", "")

        onSuccess(
            PreferencesData(
                key = prefData.key,
                value = value.encodeToJsonElement()
            )
        )
    }

    private fun handleGetPackageInfo() {
        val packageInfo = activity.packageManager.getPackageInfo(activity.packageName, 0)
        onSuccess(
            PackageInfoData(
                packageName = packageInfo.packageName,
                versionName = packageInfo.versionName ?: "",
                versionCode = packageInfo.longVersionCode.toString(),
            )
        )
    }

    override fun onPermissionGranted() {
        onSuccess(
            ResultPermissionData(
                granted = true
            ),
        )
    }

    override fun onPermissionDenied(deniedList: List<String>) {
        onSuccess(
            ResultPermissionData(
                granted = false,
                deniedList = deniedList
            ),
        )
    }

    fun onRequestPermissionsResult(
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        val deniedList = mutableSetOf<String>()
        permissions.forEachIndexed { i, permission ->
            if (grantResults[i] == PackageManager.PERMISSION_DENIED) {
                PermissionUtil.findPermissionName(permission)?.let { name ->
                    deniedList.add(name)
                }
            }
        }
        if (deniedList.isNotEmpty()) {
            onPermissionDenied(deniedList.toList())
        } else {
            onPermissionGranted()
        }
    }
}