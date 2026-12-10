// Network native channel. EventChannel(register stream)과 BasicMessageChannel(unRegister 단발성)을
// 분리된 channel name(NETWORK_CHANNEL / NETWORK_CHANNEL_STREAM)으로 등록한다.
// 같은 name으로 두 채널을 등록하면 iOS에서 codec 충돌로 NSRangeException 크래시 발생.
package com.brownik.baseline.core.channel

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import io.flutter.plugin.common.EventChannel
import com.brownik.baseline.core.R
import com.brownik.baseline.core.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.core.channel.base.BaseStreamHandler
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.common.channel.ChannelReceiveData
import com.brownik.baseline.core.util.NetworkUtil
import com.brownik.baseline.core.util.extension.decodeFromString
import com.brownik.baseline.core.util.listener.ChannelListener

class NetworkChannel(
    private val activity: Activity,
    private val flutterEngine: FlutterEngine,
) : BaseBasicMessageChannel(flutterEngine, activity, "NETWORK_CHANNEL") {

    companion object {
        private const val STREAM_CHANNEL_NAME = "NETWORK_CHANNEL_STREAM"
    }

    override val messageHandler = MessageHandler<String> { _, _ -> /* no-op, see init */ }

    private val streamHandler = NetworkChannelStreamHandler(activity)

    private val eventChannel: EventChannel = EventChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        STREAM_CHANNEL_NAME,
    )

    init {
        setMessageHandlerDirect { message, reply ->
            handleMessage(message, reply)
        }
        eventChannel.setStreamHandler(streamHandler)
    }

    private fun handleMessage(message: String?, reply: BasicMessageChannel.Reply<String>) {
        val listener = PerCallChannelListener(reply, this)
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "unRegister" -> {
                    NetworkUtil.unRegisterNetworkCallback(listener)
                    // Dart는 이 호출의 응답을 기다린다 (응답이 없으면 15초 timeout)
                    listener.onSuccess()
                }
                else -> listener.onError(R.string.commonError)
            }
        } catch (e: Exception) {
            listener.onError(R.string.commonError)
        }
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
        private val parent: NetworkChannel,
    ) : ChannelListener {
        override fun onSuccess(data: BaseSerializable?) {
            parent.replyTo(reply, success = true, data = data, error = null)
        }

        override fun onError(error: Int?) {
            parent.replyTo(reply, success = false, data = null, error = error)
        }
    }
}

private class NetworkChannelStreamHandler(private val activity: Activity) :
    BaseStreamHandler(activity) {

    override fun onListen(arguments: Any?, eventSink: EventChannel.EventSink?) {
        this.eventSink = eventSink
        try {
            val data = arguments.toString().decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "register" -> NetworkUtil.registerNetworkCallback(this)
                else -> onError()
            }
        } catch (e: Exception) {
            onError()
        }
    }

    override fun onCancel(arguments: Any?) {
        NetworkUtil.unRegisterNetworkCallback(this)
        eventSink = null
    }
}
