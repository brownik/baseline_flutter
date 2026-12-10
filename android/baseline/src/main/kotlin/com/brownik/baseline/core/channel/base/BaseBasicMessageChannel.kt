package com.brownik.baseline.core.channel.base

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.StringCodec
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.common.channel.ChannelSendData
import com.brownik.baseline.core.util.BaseLog
import com.brownik.baseline.core.util.extension.encodeToJsonElement
import com.brownik.baseline.core.util.extension.encodeToString
import com.brownik.baseline.core.util.listener.ChannelListener

abstract class BaseBasicMessageChannel(
    flutterEngine: FlutterEngine,
    private val activity: Activity,
    private val channelName: String,
) : ChannelListener {

    private val messageChannel: BasicMessageChannel<String> = BasicMessageChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        channelName,
        StringCodec.INSTANCE
    )

    var reply: BasicMessageChannel.Reply<String>? = null

    abstract val messageHandler: BasicMessageChannel.MessageHandler<String>

    protected fun setupMessageHandler() {
        messageChannel.setMessageHandler(messageHandler)
    }

    // 새 핸들러가 자체적으로 messageHandler를 등록할 때 사용. base의 setupMessageHandler를 우회.
    protected fun setMessageHandlerDirect(handler: BasicMessageChannel.MessageHandler<String>) {
        messageChannel.setMessageHandler(handler)
    }

    override fun onSuccess(data: BaseSerializable?) {
        sendReply(success = true, data = data)
    }

    override fun onError(error: Int?) {
        sendReply(success = false, error = error)
    }

    fun sendMessage(message: String?) {
        messageChannel.send(message) { reply -> }
    }

    private fun sendReply(
        success: Boolean,
        data: BaseSerializable? = null,
        error: Int? = null,
    ) {
        sendReplyTo(this.reply, success = success, data = data, error = error)
    }

    // race-safe reply 헬퍼. this.reply 슬롯이 덮어써져도 호출 시점에 capture된 reply로 응답 가능.
    // 새 채널/handler가 closure로 reply를 capture해서 사용할 때 호출.
    protected fun sendReplyTo(
        reply: BasicMessageChannel.Reply<String>?,
        success: Boolean,
        data: BaseSerializable? = null,
        error: Int? = null,
    ) {
        try {
            reply?.reply(
                ChannelSendData(
                    success = success,
                    data = data?.encodeToJsonElement(),
                    error = error?.let { activity.resources.getString(it) },
                ).encodeToString()
            )
        } catch (e: Exception) {
            BaseLog.d("sendReplyTo: ${e.message}")
        }
    }
}