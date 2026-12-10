package com.brownik.baseline.core.model.social.sms

import com.brownik.baseline.core.model.BaseSerializable
import kotlinx.serialization.Serializable

@Serializable
data class SmsShareData(
    val message: String
) : BaseSerializable