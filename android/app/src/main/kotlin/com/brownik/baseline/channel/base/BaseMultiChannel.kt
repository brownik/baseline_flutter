package com.brownik.baseline.channel.base

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.StringCodec
import com.brownik.baseline.model.BaseSerializable
import com.brownik.baseline.model.common.channel.ChannelSendData
import com.brownik.baseline.util.BaseLog
import com.brownik.baseline.util.extension.encodeToJsonElement
import com.brownik.baseline.util.extension.encodeToString
import com.brownik.baseline.util.listener.ChannelListener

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
        try {
            this.reply?.reply(
                ChannelSendData(
                    success = success,
                    data = data?.encodeToJsonElement(),
                    error = error?.let { activity.resources.getString(it) },
                ).encodeToString()
            )
        } catch (e: Exception) {
            BaseLog.d("sendReply: ${e.message}")
        }
    }
}