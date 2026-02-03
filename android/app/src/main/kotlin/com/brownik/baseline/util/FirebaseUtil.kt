package com.brownik.baseline.util

import android.content.Context
import com.google.firebase.analytics.*
import com.google.firebase.crashlytics.*
import com.google.firebase.messaging.FirebaseMessaging
import com.google.firebase.remoteconfig.*
import com.brownik.baseline.model.BaseSerializable
import com.brownik.baseline.model.firebase.MessagingTokenData
import com.brownik.baseline.util.extension.decodeFromString
import com.brownik.baseline.util.listener.ChannelListener
import com.brownik.baseline.R
import kotlin.onSuccess

object FirebaseUtil {

    var channelListener: ChannelListener? = null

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
        channelListener = listener
        FirebaseRemoteConfig.getInstance().apply {
            setConfigSettingsAsync(
                remoteConfigSettings {
                    minimumFetchIntervalInSeconds = 0
                }
            )
            fetchAndActivate().addOnCompleteListener {
                if (it.isSuccessful) {
                    val result = getString(key).decodeFromString<T>()

                    channelListener?.onSuccess(result)
                } else {
                    channelListener?.onError(R.string.remoteConfigUnDefineError)
                }
            }
        }
    }

    fun getToken(
        listener: ChannelListener
    ) {
        channelListener = listener
        FirebaseMessaging.getInstance().token.apply {
            addOnSuccessListener {
                channelListener?.onSuccess(MessagingTokenData(it))
            }
            addOnFailureListener {
                channelListener?.onError(R.string.fcmTokenError)
            }
        }
    }
}