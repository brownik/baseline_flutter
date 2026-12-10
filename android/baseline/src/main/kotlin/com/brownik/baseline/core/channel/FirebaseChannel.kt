// Firebase native channel. reply 슬롯이 동시 호출에 덮어써지는 race를 막기 위해
// 메시지 수신 시점의 reply를 closure로 capture하여 per-call listener에 전달.
package com.brownik.baseline.core.channel

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import com.brownik.baseline.core.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.common.channel.ChannelReceiveData
import com.brownik.baseline.core.model.common.network.InsideNetworkData
import com.brownik.baseline.core.model.common.network.ServerListData
import com.brownik.baseline.core.model.firebase.NotificationTapData
import com.brownik.baseline.core.model.firebase.RemoteConfigData
import com.brownik.baseline.core.util.NotificationTapStore
import com.brownik.baseline.core.util.FirebaseUtil
import com.brownik.baseline.core.util.extension.decodeFromString
import com.brownik.baseline.core.util.extension.deserialization
import com.brownik.baseline.core.util.listener.ChannelListener

class FirebaseChannel(
    activity: Activity,
    flutterEngine: FlutterEngine
) : BaseBasicMessageChannel(flutterEngine, activity, "FIREBASE_CHANNEL") {

    // base는 추상 messageHandler를 요구하지만, 본 채널은 자체 핸들러를 사용하므로 no-op로 충족.
    override val messageHandler = MessageHandler<String> { _, _ -> /* no-op */ }

    init {
        // 메시지 수신 시점의 reply를 closure로 capture하여 per-call listener로 전달.
        setMessageHandlerDirect { message, reply ->
            handleMessage(message, reply)
        }
    }

    private fun handleMessage(message: String?, reply: BasicMessageChannel.Reply<String>) {
        val listener = PerCallChannelListener(reply, this)
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "getToken" -> FirebaseUtil.getToken(listener)
                "getRemoteConfig" -> handleGetRemoteConfig(data, listener)
                "getNotificationTap" -> listener.onSuccess(NotificationTapData(NotificationTapStore.take()))
                else -> listener.onError()
            }
        } catch (e: Exception) {
            listener.onError()
        }
    }

    private fun handleGetRemoteConfig(data: ChannelReceiveData, listener: ChannelListener) {
        val remoteConfigData = data.data!!.deserialization<RemoteConfigData>()
        when (remoteConfigData.key) {
            "insideNetwork" -> {
                FirebaseUtil.getRemoteConfig<InsideNetworkData>(remoteConfigData.key, listener)
            }
            "serverList" -> {
                FirebaseUtil.getRemoteConfig<ServerListData>(remoteConfigData.key, listener)
            }
            else -> listener.onError()
        }
    }

    /** 앱 실행 중 알림 탭을 Dart에 알린다. Dart는 getNotificationTap으로 데이터를 가져간다. */
    fun notifyNotificationTap() = sendMessage("notificationTap")

    // protected sendReplyTo 접근을 위한 internal bridge.
    internal fun replyTo(
        reply: BasicMessageChannel.Reply<String>,
        success: Boolean,
        data: BaseSerializable?,
        error: Int?,
    ) {
        sendReplyTo(reply, success = success, data = data, error = error)
    }

    // race-safe: capture한 reply를 통해 응답.
    private class PerCallChannelListener(
        private val reply: BasicMessageChannel.Reply<String>,
        private val parent: FirebaseChannel,
    ) : ChannelListener {
        override fun onSuccess(data: BaseSerializable?) {
            parent.replyTo(reply, success = true, data = data, error = null)
        }

        override fun onError(error: Int?) {
            parent.replyTo(reply, success = false, data = null, error = error)
        }
    }
}
