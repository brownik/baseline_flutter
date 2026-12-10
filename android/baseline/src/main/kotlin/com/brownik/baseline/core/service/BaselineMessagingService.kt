// 앱 FCMService가 상속하는 공통 FCM 수신 처리: 포그라운드 메시지를 알림으로 표시하고 탭 시 launchActivity를 연다 (baseline 소유)
package com.brownik.baseline.core.service

import android.app.Activity
import android.app.PendingIntent
import android.content.Intent
import android.os.Bundle
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import com.brownik.baseline.core.util.showNotification

abstract class BaselineMessagingService : FirebaseMessagingService() {

    companion object {
        const val NOTIFICATION_DATA = "NOTIFICATION_DATA"
        const val FCM_SERVICE = "FCM_SERVICE_CHANNEL"
    }

    /** 알림을 탭했을 때 열 Activity (보통 앱의 MainActivity) */
    protected abstract val launchActivity: Class<out Activity>

    /** 알림 제목/본문이 비어 있을 때 표시할 기본값 */
    protected open val defaultTitle: String = "알림"
    protected open val defaultContent: String = "BaseLine"

    override fun onNewToken(token: String) {
        super.onNewToken(token)
    }

    override fun onMessageReceived(message: RemoteMessage) {
        super.onMessageReceived(message)

        val bundle = Bundle().apply {
            putParcelable(
                NOTIFICATION_DATA,
                message
            )
        }

        val intent = Intent(applicationContext, launchActivity).apply {
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtras(bundle)
        }

        val pendingIntent = PendingIntent.getActivity(
            applicationContext,
            0,
            intent,
            PendingIntent.FLAG_IMMUTABLE
        )

        message.notification?.let {
            showNotification(
                context = applicationContext,
                channelName = FCM_SERVICE,
                title = it.title ?: defaultTitle,
                content = it.body ?: defaultContent,
                intent = pendingIntent
            )
        }
    }
}
