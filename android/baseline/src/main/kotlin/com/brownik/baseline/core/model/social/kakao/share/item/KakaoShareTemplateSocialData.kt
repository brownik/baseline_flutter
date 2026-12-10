package com.brownik.baseline.core.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class KakaoShareTemplateSocialData(
    val likeCount: Int?,
    val commentCount: Int?,
    val sharedCount: Int?,
) : BaseSerializable