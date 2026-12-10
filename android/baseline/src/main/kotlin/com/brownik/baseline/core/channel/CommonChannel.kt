// Common native channel. 메시지 수신 시점의 reply를 closure로 capture하여 per-call listener로
// 전달. 권한 결과는 PermissionUtil이 비동기로 통보하므로 진행 중인 reply를 별도 슬롯에 보관.
package com.brownik.baseline.core.channel

import com.brownik.baseline.core.model.identity.RestoreCredentialRequestData
import com.brownik.baseline.core.model.identity.RestoreCredentialResultData
import com.brownik.baseline.core.util.RestoreCredentialUtil
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import com.brownik.baseline.core.R
import com.brownik.baseline.core.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.common.LinkData
import com.brownik.baseline.core.model.common.channel.ChannelReceiveData
import com.brownik.baseline.core.model.common.`package`.PackageInfoData
import com.brownik.baseline.core.model.common.permission.RequestPermissionData
import com.brownik.baseline.core.model.common.permission.ResultPermissionData
import com.brownik.baseline.core.model.common.preferences.PreferencesData
import com.brownik.baseline.core.util.PermissionUtil
import com.brownik.baseline.core.util.PreferencesUtil
import com.brownik.baseline.core.util.extension.decodeFromString
import com.brownik.baseline.core.util.extension.deserialization
import com.brownik.baseline.core.util.extension.encodeToJsonElement
import com.brownik.baseline.core.util.listener.ChannelListener
import com.brownik.baseline.core.util.listener.PermissionResultListener
import androidx.core.net.toUri

class CommonChannel(
    private val activity: Activity,
    flutterEngine: FlutterEngine
) : BaseBasicMessageChannel(flutterEngine, activity, "COMMON_CHANNEL"), PermissionResultListener {

    override val messageHandler = MessageHandler<String> { _, _ -> /* no-op, see init */ }

    // 권한 요청의 native 콜백(onRequestPermissionsResult)은 비동기. 해당 요청의 reply만 별도 보관.
    private var pendingPermissionReply: BasicMessageChannel.Reply<String>? = null

    init {
        setMessageHandlerDirect { message, reply ->
            handleMessage(message, reply)
        }
    }

    private fun handleMessage(message: String?, reply: BasicMessageChannel.Reply<String>) {
        val listener = PerCallChannelListener(reply, this)
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "getPackageInfo" -> handleGetPackageInfo(listener)
                "requestPermission" -> handleRequestPermission(data, reply)
                "openSettings" -> handleOpenSettings(listener)
                "openExternalLink" -> handleOpenExternalLink(data, listener)
                "putPreferences" -> handlePutPreferences(data, listener)
                "getPreferences" -> handleGetPreferences(data, listener)
                "createRestoreCredential" -> handleRestoreCredential(data, listener) {
                    RestoreCredentialUtil.create(activity, it!!)
                }
                "getRestoreCredential" -> handleRestoreCredential(data, listener) {
                    RestoreCredentialUtil.get(activity, it!!)
                }
                "clearRestoreCredential" -> handleRestoreCredential(null, listener) {
                    RestoreCredentialUtil.clear(activity)
                }
                else -> listener.onError()
            }
        } catch (e: Exception) {
            listener.onError()
        }
    }

    // Restore Credentials는 suspend API라 코루틴에서 실행하고, 결과(성공/사유)는 항상 데이터로 응답한다.
    private val restoreCredentialScope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    private fun handleRestoreCredential(
        data: ChannelReceiveData?,
        listener: ChannelListener,
        block: suspend (requestJson: String?) -> RestoreCredentialResultData,
    ) {
        val requestJson = data?.data?.deserialization<RestoreCredentialRequestData>()?.requestJson
        restoreCredentialScope.launch {
            listener.onSuccess(block(requestJson))
        }
    }

    private fun handleRequestPermission(
        data: ChannelReceiveData,
        reply: BasicMessageChannel.Reply<String>
    ) {
        val permissionData = data.data!!.deserialization<RequestPermissionData>()
        pendingPermissionReply = reply
        PermissionUtil.checkPermission(
            activity = activity,
            permissionNames = permissionData.permissionNames.toTypedArray(),
            listener = this,
        )
    }

    private fun handleOpenSettings(listener: ChannelListener) {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            this.data = Uri.fromParts("package", activity.packageName, null)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        activity.startActivity(intent)
        listener.onSuccess()
    }

    private fun handleOpenExternalLink(data: ChannelReceiveData, listener: ChannelListener) {
        val linkData = data.data!!.deserialization<LinkData>()
        val intent = Intent(Intent.ACTION_VIEW).setData(linkData.url.toUri())
        activity.startActivity(intent)
        listener.onSuccess()
    }

    private fun handlePutPreferences(data: ChannelReceiveData, listener: ChannelListener) {
        val prefData = data.data!!.deserialization<PreferencesData>()
        val result = PreferencesUtil.put(
            key = prefData.key,
            value = prefData.value.toString()
        )
        if (result) listener.onSuccess() else listener.onError(R.string.preferencesError)
    }

    private fun handleGetPreferences(data: ChannelReceiveData, listener: ChannelListener) {
        val prefData = data.data!!.deserialization<PreferencesData>()
        val value = PreferencesUtil.get(
            key = prefData.key,
            default = prefData.defaultValue.toString()
        ).replace("\"", "")

        listener.onSuccess(
            PreferencesData(
                key = prefData.key,
                value = value.encodeToJsonElement()
            )
        )
    }

    private fun handleGetPackageInfo(listener: ChannelListener) {
        val packageInfo = activity.packageManager.getPackageInfo(activity.packageName, 0)
        listener.onSuccess(
            PackageInfoData(
                packageName = packageInfo.packageName,
                versionName = packageInfo.versionName ?: "",
                versionCode = packageInfo.longVersionCode.toString(),
            )
        )
    }

    override fun onPermissionGranted() {
        replyPermission(success = true, data = ResultPermissionData(granted = true))
    }

    override fun onPermissionDenied(deniedList: List<String>) {
        replyPermission(
            success = true,
            data = ResultPermissionData(granted = false, deniedList = deniedList)
        )
    }

    fun onRequestPermissionsResult(
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        val deniedList = mutableSetOf<String>()
        permissions.forEachIndexed { i, permission ->
            // 요청이 중단되면 grantResults가 비어 온다 (Activity 재생성 등). 이 경우 거부로 본다.
            if (grantResults.getOrNull(i) != PackageManager.PERMISSION_GRANTED) {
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

    private fun replyPermission(success: Boolean, data: BaseSerializable) {
        val reply = pendingPermissionReply ?: return
        pendingPermissionReply = null
        replyTo(reply, success = success, data = data, error = null)
    }

    internal fun replyTo(
        reply: BasicMessageChannel.Reply<String>,
        success: Boolean,
        data: BaseSerializable?,
        error: Int?,
    ) {
        sendReplyTo(reply, success = success, data = data, error = error)
    }

    private class PerCallChannelListener(
        private val reply: BasicMessageChannel.Reply<String>,
        private val parent: CommonChannel,
    ) : ChannelListener {
        override fun onSuccess(data: BaseSerializable?) {
            parent.replyTo(reply, success = true, data = data, error = null)
        }

        override fun onError(error: Int?) {
            parent.replyTo(reply, success = false, data = null, error = error)
        }
    }
}
