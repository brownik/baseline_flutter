package com.brownik.baseline.channel.base

import android.app.Activity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import com.brownik.baseline.model.BaseSerializable
import com.brownik.baseline.model.common.channel.ChannelSendData
import com.brownik.baseline.util.extension.encodeToString
import com.brownik.baseline.util.extension.toJsonObject
import com.brownik.baseline.util.listener.ChannelListener

abstract class BaseStreamHandler(private val activity: Activity) : EventChannel.StreamHandler,
    ChannelListener {
    protected var eventSink: EventSink? = null

    override fun onSuccess(data: BaseSerializable?) {
        sendEvent(success = true, data = data)
    }

    override fun onError(error: Int?) {
        sendEvent(success = false, error = error)
    }

    private fun sendEvent(
        success: Boolean,
        data: BaseSerializable? = null,
        error: Int? = null,
    ) {
        CoroutineScope(Dispatchers.Main).launch {
            eventSink?.success(
                ChannelSendData(
                    success = success,
                    data = data?.toJsonObject(),
                    error = error?.let { activity.resources.getString(it) },
                ).encodeToString()
            )
        }
    }
}