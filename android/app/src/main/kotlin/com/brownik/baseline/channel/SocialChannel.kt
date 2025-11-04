package com.brownik.baseline.channel

import android.app.Activity
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import com.brownik.baseline.R
import com.brownik.baseline.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.model.common.channel.ChannelReceiveData
import com.brownik.baseline.model.social.LocationData
import com.brownik.baseline.model.social.SocialTypeData
import com.brownik.baseline.model.social.kakao.share.KakaoShareTemplateData
import com.brownik.baseline.util.extension.decodeFromString
import com.brownik.baseline.util.extension.deserialization
import com.brownik.baseline.util.social.kakao.KakaoUtil
import com.brownik.baseline.util.social.naver.NaverUtil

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
                "kakaoShare" -> handleKakaoShare(data)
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
            "naver" -> {
                NaverUtil.signIn(context = activity, this)
            }

            "kakao" -> {
                KakaoUtil.signIn(context = activity, this)
            }

            "apple" -> {
                onError(R.string.signInOther)
            }
        }
    }

    private fun handleSignOut(data: ChannelReceiveData) {
        val type = data.data!!.deserialization<SocialTypeData>()
        when (type.type) {
            "naver" -> {
                NaverUtil.signOut()
                onSuccess()
            }

            "kakao" -> {
                KakaoUtil.signOut()
                onSuccess()
            }
        }
    }

    private fun handleKakaoShare(data: ChannelReceiveData) {
        val shareData = data.data!!.deserialization<KakaoShareTemplateData>()
        KakaoUtil.share(activity, shareData, this)
    }

    private fun handleOpenMap(data: ChannelReceiveData) {
        val locationData = data.data!!.deserialization<LocationData>()
        when (locationData.type) {
            "kakao" -> {
                val intent = Intent(
                    Intent.ACTION_VIEW,
                    Uri.parse("kakaomap://look?p=${locationData.lat},${locationData.lng}")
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
                        Uri.parse("market://details?id=net.daum.android.map"),
                    )
                    activity.startActivity(marketIntent)
                    onSuccess()
                }
            }
        }
    }
}