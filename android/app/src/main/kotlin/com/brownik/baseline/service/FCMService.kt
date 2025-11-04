package com.brownik.baseline.service

import android.app.PendingIntent
import android.content.Intent
import android.os.Bundle
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import com.brownik.baseline.ui.MainActivity
import com.brownik.baseline.util.showNotification

class FCMService : FirebaseMessagingService() {

    companion object {
        const val NOTIFICATION_DATA = "NOTIFICATION_DATA"
        const val FCM_SERVICE = "FCM_SERVICE_CHANNEL"
    }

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

        val intent = Intent(applicationContext, MainActivity::class.java).apply {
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
                title = it.title ?: "알림",
                content = it.body ?: "BaseLine",
                intent = pendingIntent
            )
        }
    }
}