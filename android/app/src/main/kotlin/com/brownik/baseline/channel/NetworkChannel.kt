package com.brownik.baseline.channel

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import io.flutter.plugin.common.EventChannel
import com.brownik.baseline.channel.base.BaseMultiChannel
import com.brownik.baseline.channel.base.BaseStreamHandler
import com.brownik.baseline.model.common.channel.ChannelReceiveData
import com.brownik.baseline.util.NetworkUtil
import com.brownik.baseline.util.extension.decodeFromString

class NetworkChannel(
    private val activity: Activity,
    flutterEngine: FlutterEngine,
) : BaseMultiChannel(flutterEngine, activity, "NETWORK_CHANNEL") {

    override val messageHandler = MessageHandler { message, reply ->
        this.reply = reply
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "unRegister" -> {
                    NetworkUtil.unRegisterNetworkCallback(this)
                }
            }
        } catch (e: Exception) {
            onError()
        }
    }

    override val streamHandler: BaseStreamHandler = NetworkChannelStreamHandler(activity)

    init {
        setupMessageHandler()
        setupStreamHandler()
    }
}

private class NetworkChannelStreamHandler(private val activity: Activity) :
    BaseStreamHandler(activity) {

    override fun onListen(arguments: Any?, eventSink: EventChannel.EventSink?) {
        this.eventSink = eventSink
        try {
            val data = arguments.toString().decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "register" -> {
                    NetworkUtil.registerNetworkCallback(this)
                }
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