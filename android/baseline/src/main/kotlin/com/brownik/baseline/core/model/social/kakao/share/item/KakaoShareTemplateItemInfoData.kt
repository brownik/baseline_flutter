package com.brownik.baseline.core.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class KakaoShareTemplateItemInfoData (
    val item: String,
    val itemOp: String,
) : BaseSerializable