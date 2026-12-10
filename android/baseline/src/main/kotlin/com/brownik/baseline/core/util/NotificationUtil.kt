package com.brownik.baseline.core.util

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.brownik.baseline.core.R
import java.util.UUID

// 알림 채널 ID는 R.string.notification_channel_id (기본값은 라이브러리 리소스, 프로젝트는 project.properties로 지정).
// 배포된 앱의 채널 ID를 바꾸면 기존 사용자의 채널 설정이 새 채널로 초기화되므로 이관 전 값을 유지한다.
private fun channelId(context: Context) = context.getString(R.string.notification_channel_id)

fun showNotification(
    context: Context,
    channelName: String,
    title: String,
    content: String,
    intent: PendingIntent? = null,
    id: Int = UUID.randomUUID().hashCode(),
    importance: Int = NotificationManager.IMPORTANCE_HIGH
) {
    val channel = getNotificationChannel(channelId(context), channelName, importance)
    val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    manager.createNotificationChannel(channel)
    val builder = getNotificationBuilder(context, title, content, intent)

    val notificationManager = NotificationManagerCompat.from(context)

    if (ActivityCompat.checkSelfPermission(
            context,
            Manifest.permission.POST_NOTIFICATIONS
        ) == PackageManager.PERMISSION_GRANTED
    ) {
        notificationManager.notify(id, builder.build())
    }
}

fun getNotificationChannel(
    channelId: String,
    channelName: String,
    importance: Int
): NotificationChannel = NotificationChannel(channelId, channelName, importance)

fun getNotificationBuilder(
    context: Context,
    title: String,
    content: String,
    intent: PendingIntent? = null
): NotificationCompat.Builder =
    NotificationCompat.Builder(context, channelId(context))
        .setSmallIcon(context.applicationInfo.icon) // 앱 모듈의 런처 아이콘 (라이브러리에서 R.mipmap 참조 불가)
        .setContentTitle(title)
        .setContentText(content)
        .setContentIntent(intent)
        .setAutoCancel(true)

