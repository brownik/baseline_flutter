// 사용자가 탭한 푸시 알림의 FCM data (Dart getNotificationTap 응답)
package com.brownik.baseline.core.model.firebase

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class NotificationTapData(
    val data: Map<String, String>? = null,
) : BaseSerializable
