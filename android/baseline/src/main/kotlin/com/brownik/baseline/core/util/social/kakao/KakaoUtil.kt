package com.brownik.baseline.core.util.social.kakao

import android.content.Context
import com.kakao.sdk.auth.model.OAuthToken
import com.kakao.sdk.common.KakaoSdk
import com.kakao.sdk.common.model.ClientError
import com.kakao.sdk.common.model.ClientErrorCause
import com.kakao.sdk.share.ShareClient
import com.kakao.sdk.template.model.DefaultTemplate
import com.kakao.sdk.user.UserApiClient
import com.brownik.baseline.core.R
import com.brownik.baseline.core.model.social.SignInData
import com.brownik.baseline.core.model.social.kakao.share.template.KakaoShareCalendarTemplateData
import com.brownik.baseline.core.model.social.kakao.share.template.KakaoShareCommerceTemplateData
import com.brownik.baseline.core.model.social.kakao.share.template.KakaoShareFeedTemplateData
import com.brownik.baseline.core.model.social.kakao.share.template.KakaoShareListTemplateData
import com.brownik.baseline.core.model.social.kakao.share.template.KakaoShareLocationTemplateData
import com.brownik.baseline.core.model.social.kakao.share.KakaoShareTemplateData
import com.brownik.baseline.core.model.social.kakao.share.template.KakaoShareTextTemplateData
import com.brownik.baseline.core.util.extension.decodeFromString
import com.brownik.baseline.core.util.extension.encodeToString
import com.brownik.baseline.core.util.listener.ChannelListener

object KakaoUtil {

    private var channelListener: ChannelListener? = null

    fun init(context: Context) {
        KakaoSdk.init(
            context,
            context.resources.getString(R.string.native_app_key)
        )
    }

    fun signIn(
        context: Context,
        listener: ChannelListener
    ) {
        channelListener = listener

        val serviceTerms = listOf(
            "profile_nickname",
            "account_email",
            "name",
        )
        // 모든 분기에서 token 또는 error 중 하나가 listener에 도달하도록 작성.
        // token/error 둘 다 nil인 케이스(기기/SDK 버전별 발생 가능)에서도 reply 누락 차단.
        val callback: (OAuthToken?, Throwable?) -> Unit = { token, error ->
            if (token != null) {
                getMe(token)
            } else {
                handleError(error)
            }
        }
        if (UserApiClient.instance.isKakaoTalkLoginAvailable(context)) {
            UserApiClient.instance.loginWithKakaoTalk(
                context,
                serviceTerms = serviceTerms,
            ) { token, error ->
                if (token != null) {
                    getMe(token)
                } else if (error is ClientError && error.reason == ClientErrorCause.Cancelled) {
                    // 사용자가 카카오톡에서 직접 취소한 경우는 계정 로그인으로 넘기지 않는다 (카카오 공식 가이드)
                    handleError(error)
                } else {
                    // 그 외 KakaoTalk 흐름 실패(token/error 둘 다 null 포함) → KakaoAccount fallback.
                    UserApiClient.instance.loginWithKakaoAccount(
                        context,
                        serviceTerms = serviceTerms,
                        callback = callback
                    )
                }
            }
        } else {
            UserApiClient.instance.loginWithKakaoAccount(
                context,
                serviceTerms = serviceTerms,
                callback = callback
            )
        }
    }

    fun signOut() = UserApiClient.instance.logout { _ -> }

    private fun getMe(token: OAuthToken?) {
        UserApiClient.instance.me { user, error ->
            // user != null이면 성공으로 reply. 그 외 모든 케이스(error 포함, nil-nil 포함)는 onError로 reply 보장.
            if (user != null) {
                val signInData = SignInData(
                    type = "K",
                    id = (user.id ?: "").toString(),
                    accessToken = token?.accessToken,
                    name = user.kakaoAccount?.name ?: "",
                    email = user.kakaoAccount?.email ?: "",
                )
                channelListener?.onSuccess(signInData)
            } else {
                handleError(error)
            }
        }
    }

    private fun handleError(error: Throwable?) {
        var messageId: Int = R.string.signInFail
        error?.let {
            messageId = when {
                it is ClientError && it.reason == ClientErrorCause.Cancelled -> R.string.signInCancel
                it.message?.contains("network", ignoreCase = true) == true -> R.string.networkError
                it.message?.contains("invalid", ignoreCase = true) == true -> R.string.authError
                else -> R.string.signInFail
            }
        }
        channelListener?.onError(messageId)
    }

    fun share(
        context: Context,
        templateData: KakaoShareTemplateData,
        listener: ChannelListener
    ) {
        channelListener = listener
        try {
            if (ShareClient.instance.isKakaoTalkSharingAvailable(context)) {
                val template = getDefaultTemplate(templateData)
                ShareClient.instance.shareDefault(
                    context, template,
                    callback = { result, error ->
                        result?.let {
                            context.startActivity(result.intent)
                            channelListener?.onSuccess()
                        }
                        error?.let {
                            channelListener?.onError(R.string.kakaoShareError)
                        }
                    },
                )
            } else {
                channelListener?.onError(R.string.kakaoNotInstallError)
            }
        } catch (e: Exception) {
            channelListener?.onError(R.string.kakaoShareError)
        }
    }

    private fun getDefaultTemplate(templateData: KakaoShareTemplateData): DefaultTemplate {
        val templateType = templateData.templateType
        val jsonString = templateData.templateData.encodeToString()
        when (templateType) {
            TemplateType.calendar.name -> {
                val data = jsonString.decodeFromString<KakaoShareCalendarTemplateData>()
                return calendarTemplate(data)
            }

            TemplateType.commerce.name -> {
                val data = jsonString.decodeFromString<KakaoShareCommerceTemplateData>()
                return commerceTemplate(data)
            }

            TemplateType.feed.name -> {
                val data = jsonString.decodeFromString<KakaoShareFeedTemplateData>()
                return feedTemplate(data)
            }

            TemplateType.list.name -> {
                val data = jsonString.decodeFromString<KakaoShareListTemplateData>()
                return listTemplate(data)
            }

            TemplateType.location.name -> {
                val data = jsonString.decodeFromString<KakaoShareLocationTemplateData>()
                return locationTemplate(data)
            }

            TemplateType.text.name -> {
                val data = jsonString.decodeFromString<KakaoShareTextTemplateData>()
                return textTemplate(data)
            }

            else -> {
                val data = jsonString.decodeFromString<KakaoShareListTemplateData>()
                return listTemplate(data)
            }
        }
    }
}