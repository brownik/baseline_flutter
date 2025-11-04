package com.brownik.baseline.channel

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import com.brownik.baseline.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.model.common.channel.ChannelReceiveData
import com.brownik.baseline.model.common.network.InsideNetworkData
import com.brownik.baseline.model.common.network.ServerListData
import com.brownik.baseline.model.firebase.RemoteConfigData
import com.brownik.baseline.util.FirebaseUtil
import com.brownik.baseline.util.extension.decodeFromString
import com.brownik.baseline.util.extension.deserialization

class FirebaseChannel(
    private val activity: Activity,
    flutterEngine: FlutterEngine
) : BaseBasicMessageChannel(flutterEngine, activity, "FIREBASE_CHANNEL") {

    override val messageHandler = MessageHandler { message, reply ->
        this.reply = reply
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "getToken" -> handleGetToken()
                "getRemoteConfig" -> handleGetRemoteConfig(data)
            }
        } catch (e: Exception) {
            onError()
        }
    }

    init {
        setupMessageHandler()
    }

    private fun handleGetToken() {
        FirebaseUtil.getToken(this)
    }

    private fun handleGetRemoteConfig(data: ChannelReceiveData) {
        val remoteConfigData = data.data!!.deserialization<RemoteConfigData>()
        when (remoteConfigData.key) {
            "insideNetwork" -> {
                FirebaseUtil.getRemoteConfig<InsideNetworkData>(remoteConfigData.key, this)
            }

            "serverList" -> {
                FirebaseUtil.getRemoteConfig<ServerListData>(remoteConfigData.key, this)
            }
        }
    }
}