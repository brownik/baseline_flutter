// Firebase native util. 토큰/원격구성 채널 호출 처리.
// 변경: race-safe 위해 전역 channelListener 슬롯 제거. caller가 전달한 listener를 callback에서 직접 사용.
package com.brownik.baseline.core.util

import android.content.Context
import com.google.firebase.analytics.*
import com.google.firebase.crashlytics.*
import com.google.firebase.messaging.FirebaseMessaging
import com.google.firebase.remoteconfig.*
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.firebase.MessagingTokenData
import com.brownik.baseline.core.util.extension.decodeFromString
import com.brownik.baseline.core.util.listener.ChannelListener
import com.brownik.baseline.core.R

object FirebaseUtil {

    private var analytics: FirebaseAnalytics? = null
    private var crashlytics: FirebaseCrashlytics? = null

    fun init(context: Context) {
        analytics = FirebaseAnalytics.getInstance(context)
        crashlytics = FirebaseCrashlytics.getInstance()
    }

    inline fun <reified T : BaseSerializable> getRemoteConfig(
        key: String,
        listener: ChannelListener
    ) {
        FirebaseRemoteConfig.getInstance().apply {
            setConfigSettingsAsync(
                remoteConfigSettings {
                    minimumFetchIntervalInSeconds = 0
                }
            )
            fetchAndActivate().addOnCompleteListener { task ->
                if (task.isSuccessful) {
                    // 값이 없거나(빈 문자열) 형식이 다르면 비동기 콜백에서 예외가 나 앱이 종료되므로 에러로 응답한다.
                    val result = runCatching { getString(key).decodeFromString<T>() }.getOrNull()
                    if (result != null) {
                        listener.onSuccess(result)
                    } else {
                        listener.onError(R.string.remoteConfigUnDefineError)
                    }
                } else {
                    listener.onError(R.string.remoteConfigUnDefineError)
                }
            }
        }
    }

    fun getToken(
        listener: ChannelListener
    ) {
        FirebaseMessaging.getInstance().token
            .addOnSuccessListener { listener.onSuccess(MessagingTokenData(it)) }
            .addOnFailureListener { listener.onError(R.string.fcmTokenError) }
            .addOnCanceledListener { listener.onError(R.string.fcmTokenError) }
    }
}
