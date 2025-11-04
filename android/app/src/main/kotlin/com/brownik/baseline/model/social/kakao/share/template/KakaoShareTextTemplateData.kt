package com.brownik.baseline.model.social.kakao.share.template

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.social.kakao.share.item.KakaoShareTemplateLinkData
import com.brownik.baseline.model.social.kakao.share.template.base.KakaoShareBaseTemplateData

@Serializable
data class KakaoShareTextTemplateData(
    val text: String,
    val link: KakaoShareTemplateLinkData? = null
) : KakaoShareBaseTemplateData()