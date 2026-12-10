// EventChannel StreamHandler 베이스. Main scope를 handler 단위로 1개 보유해 leak 차단.
package com.brownik.baseline.core.channel.base

import android.app.Activity
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.common.channel.ChannelSendData
import com.brownik.baseline.core.util.extension.encodeToString
import com.brownik.baseline.core.util.extension.toJsonObject
import com.brownik.baseline.core.util.listener.ChannelListener

abstract class BaseStreamHandler(private val activity: Activity) : EventChannel.StreamHandler,
    ChannelListener {
    protected var eventSink: EventSink? = null

    // 이벤트 emit용 단일 main scope. 매 sendEvent마다 새 scope를 만들지 않음.
    private val scope = CoroutineScope(Dispatchers.Main + SupervisorJob())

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
        scope.launch {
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
