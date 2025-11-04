package com.brownik.baseline.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class KakaoShareTemplateItemContentData(
    val profileText: String? = null,
    val profileImageUrl: String? = null,
    val titleImageUrl: String? = null,
    val titleImageText: String? = null,
    val titleImageCategory: String? = null,
    val itemList: List<KakaoShareTemplateItemInfoData>? = null,
    val sum: String? = null,
    val sumOp: String? = null,
) : BaseSerializable