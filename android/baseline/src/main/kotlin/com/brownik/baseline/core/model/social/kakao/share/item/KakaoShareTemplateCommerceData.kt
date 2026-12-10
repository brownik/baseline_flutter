package com.brownik.baseline.core.model.social.kakao.share.item

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class KakaoShareTemplateCommerceData(
    val regularPrice: Int,
    val discountPrice: Int? = null,
    val discountRate: Int? = null,
    val productName: String? = null,
    val currencyUnit: String? = null,
    val currencyUnitPosition: Int? = null,
    val fixedDiscountPrice: Int? = null,
) : BaseSerializable