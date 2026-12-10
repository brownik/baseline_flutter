package com.brownik.baseline.core.model.social.kakao.share.template

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateContentData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateSocialData
import com.brownik.baseline.core.model.social.kakao.share.template.base.KakaoShareBaseTemplateData

@Serializable
data class KakaoShareLocationTemplateData(
    val address: String,
    val addressTitle: String,
    val content: KakaoShareTemplateContentData? = null,
    val social: KakaoShareTemplateSocialData? = null,
) : KakaoShareBaseTemplateData()