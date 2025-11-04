package com.brownik.baseline.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class KakaoShareTemplateItemInfoData (
    val item: String,
    val itemOp: String,
) : BaseSerializable