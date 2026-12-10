package com.brownik.baseline.core.model.social.kakao.share.template

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateButtonData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateContentData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateItemContentData
import com.brownik.baseline.core.model.social.kakao.share.item.KakaoShareTemplateSocialData
import com.brownik.baseline.core.model.social.kakao.share.template.base.KakaoShareBaseTemplateData

@Serializable
data class KakaoShareFeedTemplateData(
    val content: KakaoShareTemplateContentData? = null,
    val itemContent: KakaoShareTemplateItemContentData? = null,
    val social: KakaoShareTemplateSocialData? = null,
    val buttons: List<KakaoShareTemplateButtonData>? = null
) : KakaoShareBaseTemplateData()