package com.brownik.baseline.util.social.kakao

import android.content.Context
import com.kakao.sdk.auth.model.OAuthToken
import com.kakao.sdk.common.KakaoSdk
import com.kakao.sdk.common.model.ClientError
import com.kakao.sdk.common.model.ClientErrorCause
import com.kakao.sdk.share.ShareClient
import com.kakao.sdk.template.model.DefaultTemplate
import com.kakao.sdk.user.UserApiClient
import com.brownik.baseline.R
import com.brownik.baseline.model.social.SignInData
import com.brownik.baseline.model.social.kakao.share.template.KakaoShareCalendarTemplateData
import com.brownik.baseline.model.social.kakao.share.template.KakaoShareCommerceTemplateData
import com.brownik.baseline.model.social.kakao.share.template.KakaoShareFeedTemplateData
import com.brownik.baseline.model.social.kakao.share.template.KakaoShareListTemplateData
import com.brownik.baseline.model.social.kakao.share.template.KakaoShareLocationTemplateData
import com.brownik.baseline.model.social.kakao.share.KakaoShareTemplateData
import com.brownik.baseline.model.social.kakao.share.template.KakaoShareTextTemplateData
import com.brownik.baseline.util.extension.decodeFromString
import com.brownik.baseline.util.extension.encodeToString
import com.brownik.baseline.util.listener.ChannelListener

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
        val callback: (OAuthToken?, Throwable?) -> Unit = { token, error ->
            token?.let {
                getMe(token)
            }
            error?.let {
                handleError(it)
            }
        }
        if (UserApiClient.instance.isKakaoTalkLoginAvailable(context)) {
            UserApiClient.instance.loginWithKakaoTalk(
                context,
                serviceTerms = serviceTerms,
            ) { token, error ->
                token?.let {
                    getMe(token)
                }
                error?.let {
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
            user?.apply {
                val signInData = SignInData(
                    type = "K",
                    id = (id ?: "").toString(),
                    accessToken = token?.accessToken,
                    name = kakaoAccount?.name ?: "",
                    email = kakaoAccount?.email ?: "",
                )
                channelListener?.onSuccess(signInData)
            }

            error?.message?.let {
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