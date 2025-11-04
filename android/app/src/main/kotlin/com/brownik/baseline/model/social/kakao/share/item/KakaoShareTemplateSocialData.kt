package com.brownik.baseline.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class KakaoShareTemplateSocialData(
    val likeCount: Int?,
    val commentCount: Int?,
    val sharedCount: Int?,
) : BaseSerializable