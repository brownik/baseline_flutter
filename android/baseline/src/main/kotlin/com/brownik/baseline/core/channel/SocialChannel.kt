// Social native channel. 메시지 수신 시점의 reply를 closure로 capture하여 per-call listener로 전달.
// 모든 분기에 default → onError 보장으로 reply 누락 차단.
package com.brownik.baseline.core.channel

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.BasicMessageChannel
import io.flutter.plugin.common.BasicMessageChannel.MessageHandler
import com.brownik.baseline.core.R
import com.brownik.baseline.core.channel.base.BaseBasicMessageChannel
import com.brownik.baseline.core.model.BaseSerializable
import com.brownik.baseline.core.model.common.channel.ChannelReceiveData
import com.brownik.baseline.core.model.common.OpenMapData
import com.brownik.baseline.core.model.social.SocialTypeData
import com.brownik.baseline.core.model.social.kakao.share.KakaoShareTemplateData
import com.brownik.baseline.core.util.extension.decodeFromString
import com.brownik.baseline.core.util.extension.deserialization
import com.brownik.baseline.core.util.listener.ChannelListener
import com.brownik.baseline.core.util.social.kakao.KakaoUtil
import com.brownik.baseline.core.util.social.naver.NaverUtil
import androidx.core.net.toUri
import com.kakao.sdk.navi.NaviClient
import com.kakao.sdk.navi.model.CoordType
import com.kakao.sdk.navi.model.Location
import com.kakao.sdk.navi.model.NaviOption
import com.brownik.baseline.core.model.common.OpenNaviData
import com.brownik.baseline.core.model.social.SnsShareData
import com.brownik.baseline.core.model.social.sms.SmsShareData
import com.brownik.baseline.core.util.social.sms.SnsUtil

class SocialChannel(
    private val activity: Activity,
    flutterEngine: FlutterEngine
) : BaseBasicMessageChannel(flutterEngine, activity, "SOCIAL_CHANNEL") {

    override val messageHandler = MessageHandler<String> { _, _ -> /* no-op, see init */ }

    init {
        setMessageHandlerDirect { message, reply ->
            handleMessage(message, reply)
        }
    }

    private fun handleMessage(message: String?, reply: BasicMessageChannel.Reply<String>) {
        val listener = PerCallChannelListener(reply, this)
        try {
            val data = message!!.decodeFromString<ChannelReceiveData>()
            when (data.key) {
                "signIn" -> handleSignIn(data, listener)
                "signOut" -> handleSignOut(data, listener)
                "shareSns" -> handleSnsShare(data, listener)
                "openMap" -> handleOpenMap(data, listener)
                "openNavi" -> handleOpenNavi(data, listener)
                else -> listener.onError(R.string.commonError)
            }
        } catch (e: Exception) {
            listener.onError(R.string.commonError)
        }
    }

    private fun handleSignIn(data: ChannelReceiveData, listener: ChannelListener) {
        val type = data.data!!.deserialization<SocialTypeData>()
        when (type.type) {
            "N" -> NaverUtil.signIn(context = activity, listener)
            "K" -> KakaoUtil.signIn(context = activity, listener)
            "A" -> listener.onError(R.string.signInOther)
            else -> listener.onError(R.string.commonError)
        }
    }

    private fun handleSignOut(data: ChannelReceiveData, listener: ChannelListener) {
        val type = data.data!!.deserialization<SocialTypeData>()
        when (type.type) {
            "N" -> {
                NaverUtil.signOut()
                listener.onSuccess()
            }
            "K" -> {
                KakaoUtil.signOut()
                listener.onSuccess()
            }
            else -> listener.onError(R.string.commonError)
        }
    }

    private fun handleSnsShare(data: ChannelReceiveData, listener: ChannelListener) {
        val shareData = data.data!!.deserialization<SnsShareData>()
        when (shareData.socialType) {
            "K" -> {
                val kakaoData = shareData.data.deserialization<KakaoShareTemplateData>()
                KakaoUtil.share(activity, kakaoData, listener)
            }
            "S" -> {
                val smsData = shareData.data.deserialization<SmsShareData>()
                SnsUtil.share(activity, smsData, listener)
            }
            else -> listener.onError(R.string.commonError)
        }
    }

    private fun handleOpenMap(data: ChannelReceiveData, listener: ChannelListener) {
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
                } else {
                    val marketIntent = Intent(
                        Intent.ACTION_VIEW,
                        "market://details?id=net.daum.android.map".toUri(),
                    )
                    activity.startActivity(marketIntent)
                }
                listener.onSuccess()
            }
            else -> listener.onError(R.string.commonError)
        }
    }

    private fun handleOpenNavi(data: ChannelReceiveData, listener: ChannelListener) {
        val openNaviData = data.data!!.deserialization<OpenNaviData>()
        when (openNaviData.socialType) {
            "K" -> {
                if (NaviClient.instance.isKakaoNaviInstalled(activity)) {
                    val destination = Location(
                        openNaviData.title ?: "",
                        openNaviData.lng,
                        openNaviData.lat
                    )
                    val naviOptions = NaviOption(CoordType.WGS84)
                    val intent: Intent =
                        NaviClient.instance.navigateIntent(destination, naviOptions)
                    activity.startActivity(intent)
                } else {
                    val intent = Intent(
                        Intent.ACTION_VIEW,
                        "market://details?id=com.locnall.KimGiSa".toUri()
                    )
                    activity.startActivity(intent)
                }
                listener.onSuccess()
            }
            else -> listener.onError(R.string.commonError)
        }
    }

    internal fun replyTo(
        reply: BasicMessageChannel.Reply<String>,
        success: Boolean,
        data: BaseSerializable?,
        error: Int?,
    ) {
        sendReplyTo(reply, success = success, data = data, error = error)
    }

    private class PerCallChannelListener(
        private val reply: BasicMessageChannel.Reply<String>,
        private val parent: SocialChannel,
    ) : ChannelListener {
        override fun onSuccess(data: BaseSerializable?) {
            parent.replyTo(reply, success = true, data = data, error = null)
        }

        override fun onError(error: Int?) {
            parent.replyTo(reply, success = false, data = null, error = error)
        }
    }
}
