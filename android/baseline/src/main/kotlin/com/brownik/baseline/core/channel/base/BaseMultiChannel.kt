package com.brownik.baseline.core.channel.base

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.StringCodec
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.common.channel.ChannelSendData
import com.brownik.baseline.core.util.BaseLog
import com.brownik.baseline.core.util.extension.encodeToJsonElement
import com.brownik.baseline.core.util.extension.encodeToString
import com.brownik.baseline.core.util.listener.ChannelListener

abstract class BaseMultiChannel(
    flutterEngine: FlutterEngine,
    private val activity: Activity,
    private val channelName: String
) : ChannelListener {

    private val messageChannel: BasicMessageChannel<String> = BasicMessageChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        channelName,
        StringCodec.INSTANCE
    )

    private val eventChannel = EventChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        channelName,
    )

    var reply: BasicMessageChannel.Reply<String>? = null

    abstract val messageHandler: BasicMessageChannel.MessageHandler<String>

    abstract val streamHandler: BaseStreamHandler

    protected fun setupMessageHandler() {
        messageChannel.setMessageHandler(messageHandler)
    }

    // 새 핸들러가 자체적으로 messageHandler를 등록할 때 사용.
    protected fun setMessageHandlerDirect(handler: BasicMessageChannel.MessageHandler<String>) {
        messageChannel.setMessageHandler(handler)
    }

    protected fun setupStreamHandler() {
        eventChannel.setStreamHandler(streamHandler)
    }

    override fun onSuccess(data: BaseSerializable?) {
        sendReply(success = true, data = data)
    }

    override fun onError(error: Int?) {
        sendReply(success = false, error = error)
    }

    protected fun sendMessage(message: String?) {
        messageChannel.send(message) { reply -> }
    }

    fun sendReply(
        success: Boolean,
        data: BaseSerializable? = null,
        error: Int? = null,
    ) {
        sendReplyTo(this.reply, success = success, data = data, error = error)
    }

    // race-safe reply 헬퍼. closure로 capture한 reply에 응답 가능.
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