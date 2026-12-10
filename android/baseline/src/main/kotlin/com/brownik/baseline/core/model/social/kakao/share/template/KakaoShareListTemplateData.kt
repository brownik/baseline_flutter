package com.brownik.baseline.core.model.social.kakao.share.template

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateButtonData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateContentData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateLinkData
import com.brownik.baseline.core.model.social.kakao.share.template.base.KakaoShareBaseTemplateData

@Serializable
data class KakaoShareListTemplateData(
    val headerTitle: String,
    val headerLink: KakaoShareTemplateLinkData? = null,
    val contents: List<KakaoShareTemplateContentData>,
    val buttons: List<KakaoShareTemplateButtonData>? = null
) : KakaoShareBaseTemplateData()