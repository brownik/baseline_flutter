package com.brownik.baseline.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class KakaoShareTemplateContentData(
    val title: String? = null,
    val description: String? = null,
    val imageUrl: String? = null,
    val link: KakaoShareTemplateLinkData? = null,
) : BaseSerializable