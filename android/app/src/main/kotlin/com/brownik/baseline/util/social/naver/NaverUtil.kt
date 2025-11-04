package com.brownik.baseline.util.social.naver

import android.content.Context
import com.brownik.baseline.R
import com.brownik.baseline.model.social.SignInData
import com.brownik.baseline.util.listener.ChannelListener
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
                val getUserProfile: NidProfileCallback<NidProfile> = object : NidProfileCallback<NidProfile> {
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
                        handleError(errorCode.toInt(), errorDesc)
                    }
                }
                NidOAuth.getUserProfile(getUserProfile)

            }

            override fun onFailure(errorCode: String, errorDesc: String) {
                handleError(errorCode.toInt(), errorDesc)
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
                handleError(errorCode.toInt(), errorDesc)
            }
        }
        NidOAuth.logout(callback)
    }

    private fun handleError(code: Int, message: String) {
        var messageId = when (code) {
            -999 -> R.string.signInCancel
            -2, 401 -> R.string.authError
            -1 -> R.string.networkError
            else -> R.string.signInFail
        }
        if (message.contains("cancel")) {
            messageId = R.string.signInCancel
        }

        channelListener?.onError(messageId)
    }
}