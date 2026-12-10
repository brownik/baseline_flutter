// 탭한 푸시 알림 데이터를 Dart가 가져갈 때까지 보관한다 (콜드 스타트는 Dart 준비 전에 탭이 들어오므로 pull 방식)
package com.brownik.baseline.core.util

import android.content.Intent
import com.brownik.baseline.core.service.BaselineMessagingService
import com.brownik.baseline.core.util.extension.decodeFromString

object NotificationTapStore {

    private var pending: Map<String, String>? = null

    /** 가져가면 비운다 */
    @Synchronized
    fun take(): Map<String, String>? = pending.also { pending = null }

    /**
     * 알림 탭으로 열린 intent에서 FCM data를 꺼내 보관한다. 알림 탭이 아니면 false.
     * - 포그라운드 수신: BaselineMessagingService가 NOTIFICATION_DATA에 data를 JSON으로 넣는다.
     * - 백그라운드/종료 상태: 시스템이 띄운 알림을 탭하면 data 키가 extras에 그대로 들어온다.
     */
    @Synchronized
    fun saveFrom(intent: Intent?): Boolean {
        val extras = intent?.extras ?: return false
        val data: Map<String, String>? = when {
            extras.containsKey(BaselineMessagingService.NOTIFICATION_DATA) ->
                runCatching {
                    extras.getString(BaselineMessagingService.NOTIFICATION_DATA)
                        ?.decodeFromString<Map<String, String>>()
                }.getOrNull()

            extras.containsKey("google.message_id") ->
                extras.keySet()
                    .filterNot { it.startsWith("google.") || it.startsWith("gcm.") || it in SYSTEM_KEYS }
                    .associateWith { extras.get(it)?.toString().orEmpty() }

            else -> null
        }
        if (data == null) return false
        pending = data
        return true
    }

    private val SYSTEM_KEYS = setOf("from", "collapse_key", "android.intent.extra.REFERRER")
}
