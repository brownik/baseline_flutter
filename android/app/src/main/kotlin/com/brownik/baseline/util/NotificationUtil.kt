package com.brownik.baseline.util

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.brownik.baseline.R
import java.util.UUID

private const val CHANNEL_ID = "NUBIZ_HELP_DESK_CHANNEL"

fun showNotification(
    context: Context,
    channelName: String,
    title: String,
    content: String,
    intent: PendingIntent? = null,
    id: Int = UUID.randomUUID().hashCode(),
    importance: Int = NotificationManager.IMPORTANCE_HIGH
) {
    val channel = getNotificationChannel(channelName, importance)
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
    channelName: String,
    importance: Int
): NotificationChannel = NotificationChannel(CHANNEL_ID, channelName, importance)

fun getNotificationBuilder(
    context: Context,
    title: String,
    content: String,
    intent: PendingIntent? = null
): NotificationCompat.Builder =
    NotificationCompat.Builder(context, CHANNEL_ID)
        .setSmallIcon(R.mipmap.ic_launcher)
        .setContentTitle(title)
        .setContentText(content)
        .setContentIntent(intent)
        .setAutoCancel(true)

