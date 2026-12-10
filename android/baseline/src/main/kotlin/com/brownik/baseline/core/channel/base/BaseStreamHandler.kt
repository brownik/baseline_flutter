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
import com.brownik.baseline.core.util.BaseLog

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
            // 직렬화 예외(ModelUtil 미등록 타입 등)가 SupervisorJob 밖으로 나가면 앱이 종료되므로 잡아서 에러 이벤트로 보낸다.
            val encoded = runCatching {
                ChannelSendData(
                    success = success,
                    data = data?.toJsonObject(),
                    error = error?.let { activity.resources.getString(it) },
                ).encodeToString()
            }.getOrElse {
                BaseLog.e(it.toString())
                ChannelSendData(success = false, error = it.toString()).encodeToString()
            }
            eventSink?.success(encoded)
        }
    }
}
