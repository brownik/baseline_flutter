package com.brownik.baseline.core.model.social.kakao.share.template

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateButtonData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateContentData
import com.brownik.baseline.core.model.social.kakao.share.template.base.KakaoShareBaseTemplateData

@Serializable
data class KakaoShareCalendarTemplateData(
    val idType: String,
    val id: String,
    val content: KakaoShareTemplateContentData? = null,
    val buttons: List<KakaoShareTemplateButtonData>? = null
) : KakaoShareBaseTemplateData()