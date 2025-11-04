package com.brownik.baseline.model.social

import kotlinx.serialization.Serializable
import com.brownik.baseline.model.BaseSerializable

@Serializable
data class SignInData(
    val type: String,
    val id: String,
    val accessToken: String?,
    val name: String,
    val email: String,
) : BaseSerializable