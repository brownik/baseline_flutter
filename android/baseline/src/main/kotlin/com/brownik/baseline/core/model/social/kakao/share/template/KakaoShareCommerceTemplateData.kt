package com.brownik.baseline.core.model.social.kakao.share.template

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateButtonData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateCommerceData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateContentData
import com.brownik.baseline.core.model.social.kakao.share.template.base.KakaoShareBaseTemplateData

@Serializable
data class KakaoShareCommerceTemplateData(
    val content: KakaoShareTemplateContentData? = null,
    val commerce: KakaoShareTemplateCommerceData,
    val buttons: List<KakaoShareTemplateButtonData>? = null
) : KakaoShareBaseTemplateData()