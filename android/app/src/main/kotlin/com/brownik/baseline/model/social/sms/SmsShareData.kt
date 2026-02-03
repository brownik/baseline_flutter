package com.brownik.baseline.model.social.sms

import com.brownik.baseline.model.BaseSerializable
import kotlinx.serialization.Serializable

@Serializable
data class SmsShareData(
    val message: String
) : BaseSerializable