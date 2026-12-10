package com.brownik.baseline.core.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class KakaoShareTemplateLinkData(
    val webUrl: String? = null,
    val mobileUrl: String? = null,
    val androidExecutionParams: Map<String, String>? = null,
    val iosExecutionParams: Map<String, String>? = null,
) : BaseSerializable