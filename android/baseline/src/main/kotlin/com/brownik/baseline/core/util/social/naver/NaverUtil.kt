package com.brownik.baseline.core.util.social.naver

import android.content.Context
import com.brownik.baseline.core.R
import com.brownik.baseline.core.model.social.SignInData
import com.brownik.baseline.core.util.listener.ChannelListener
import com.navercorp.nid.NidOAuth
import com.navercorp.nid.NidOAuth.getAccessToken
import com.navercorp.nid.oauth.util.NidOAuthCallback
import com.navercorp.nid.profile.domain.vo.NidProfile
import com.navercorp.nid.profile.util.NidProfileCallback

object NaverUtil {

    private var channelListener: ChannelListener? = null

    fun init(context: Context) {
        NidOAuth.apply {
            initialize(
                context,
                context.resources.getString(R.string.client_id),
                context.resources.getString(R.string.client_secret),
                context.resources.getString(R.string.client_name),
            )
        }
    }

    fun signIn(
        context: Context,
        listener: ChannelListener
    ) {
        channelListener = listener
        val oauthLoginCallback = object : NidOAuthCallback {
            override fun onSuccess() {
                val getUserProfile: NidProfileCallback<NidProfile> =
                    object : NidProfileCallback<NidProfile> {
                        override fun onSuccess(result: NidProfile) {
                            val signInData = SignInData(
                                type = "N",
                                id = result.profile.id,
                                accessToken = getAccessToken().toString(),
                                name = result.profile.name,
                                email = result.profile.email,
                            )
                            channelListener?.onSuccess(signInData)
                        }

                        override fun onFailure(errorCode: String, errorDesc: String) {
                            handleError(errorCode, errorDesc)
                        }
                    }
                NidOAuth.getUserProfile(getUserProfile)

            }

            override fun onFailure(errorCode: String, errorDesc: String) {
                handleError(errorCode, errorDesc)
            }
        }

        NidOAuth.requestLogin(context, oauthLoginCallback)
    }

    fun signOut() {
        val callback = object : NidOAuthCallback {
            override fun onSuccess() {
                channelListener?.onSuccess(null)
            }

            override fun onFailure(errorCode: String, errorDesc: String) {
                handleError(errorCode, errorDesc)
            }
        }
        NidOAuth.logout(callback)
    }

    private fun handleError(code: String, message: String) {
        val messageId = when (code) {
            "user_cancel", "access_denied" -> R.string.signInCancel
            "connection_error", "server_error", "temporarily_unavailable" -> R.string.networkError
            "invalid_request", "unauthorized_client", "sdk_is_not_initialized" -> R.string.authError
            else -> R.string.signInFail
        }

        channelListener?.onError(messageId)
    }
}