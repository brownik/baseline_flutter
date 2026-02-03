package com.brownik.baseline.util.social.sms

import android.content.Context
import android.content.Intent
import androidx.core.net.toUri
import com.brownik.baseline.R
import com.brownik.baseline.model.social.sms.SmsShareData
import com.brownik.baseline.util.listener.ChannelListener

object SnsUtil {
    private var channelListener: ChannelListener? = null

    fun share(
        context: Context,
        smsData: SmsShareData,
        listener: ChannelListener
    ) {
        channelListener = listener

        val intent = Intent(Intent.ACTION_SENDTO).apply {
            data = "smsto:".toUri()
            putExtra("sms_body", smsData.message)
        }

        if (intent.resolveActivity(context.packageManager) != null) {
            listener.onSuccess()
            context.startActivity(intent)
        } else {
            listener.onError(R.string.smsNotInstallError)
        }
    }
}
