package com.brownik.baseline.channel

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import com.brownik.baseline.R
import com.brownik.baseline.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.model.common.channel.ChannelReceiveData
import com.brownik.baseline.model.social.SocialTypeData
import com.brownik.baseline.model.social.kakao.share.KakaoShareTemplateData
import com.brownik.baseline.util.extension.decodeFromString
import com.brownik.baseline.util.extension.deserialization
import com.brownik.baseline.util.social.kakao.KakaoUtil
import com.brownik.baseline.util.social.naver.NaverUtil
import androidx.core.net.toUri
import com.brownik.baseline.model.common.OpenMapData
import com.brownik.baseline.model.social.SnsShareData
import com.brownik.baseline.model.social.sms.SmsShareData
import com.brownik.baseline.util.social.sms.SnsUtil

class SocialChannel(
    private val activity: Activity,
    flutterEngine: FlutterEngine
) : BaseBasicMessageChannel(flutterEngine, activity, "SOCIAL_CHANNEL") {

    override val messageHandler = MessageHandler { message, reply ->
        this.reply = reply
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "signIn" -> handleSignIn(data)
                "signOut" -> handleSignOut(data)
                "shareSns" -> handleSnsShare(data)
                "openMap" -> handleOpenMap(data)
            }
        } catch (e: Exception) {
            onError(R.string.commonError)
        }
    }

    init {
        setupMessageHandler()
    }

    private fun handleSignIn(data: ChannelReceiveData) {
        val type = data.data!!.deserialization<SocialTypeData>()
        when (type.type) {
            "N" -> {
                NaverUtil.signIn(context = activity, this)
            }

            "K" -> {
                KakaoUtil.signIn(context = activity, this)
            }

            "A" -> {
                onError(R.string.signInOther)
            }
        }
    }

    private fun handleSignOut(data: ChannelReceiveData) {
        val type = data.data!!.deserialization<SocialTypeData>()
        when (type.type) {
            "N" -> {
                NaverUtil.signOut()
                onSuccess()
            }

            "K" -> {
                KakaoUtil.signOut()
                onSuccess()
            }
        }
    }

    private fun handleSnsShare(data: ChannelReceiveData) {
        val shareData = data.data!!.deserialization<SnsShareData>()
        when (shareData.socialType) {
            "K" -> {
                val kakaoData = shareData.data.deserialization<KakaoShareTemplateData>()
                KakaoUtil.share(activity, kakaoData, this)
            }

            "S" -> {
                val smsData = shareData.data.deserialization<SmsShareData>()
                SnsUtil.share(activity, smsData, this)
            }
        }
    }

    private fun handleOpenMap(data: ChannelReceiveData) {
        val locationData = data.data!!.deserialization<OpenMapData>()
        when (locationData.socialType) {
            "K" -> {
                val intent = Intent(
                    Intent.ACTION_VIEW,
                    "kakaomap://look?p=${locationData.lat},${locationData.lng}".toUri()
                ).apply {
                    addCategory(Intent.CATEGORY_BROWSABLE)
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                if (intent.resolveActivity(activity.packageManager) != null) {
                    activity.startActivity(intent)
                    onSuccess()
                } else {
                    val marketIntent = Intent(
                        Intent.ACTION_VIEW,
                        "market://details?id=net.daum.android.map".toUri(),
                    )
                    activity.startActivity(marketIntent)
                    onSuccess()
                }
            }
        }
    }
}