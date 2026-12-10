// Restore Credentials 채널 요청/응답 모델 (requestJson은 서버가 만든 WebAuthn 옵션 JSON)
package com.brownik.baseline.core.model.identity

import kotlinx.serialization.Serializable
import com.brownik.baseline.core.model.BaseSerializable

@Serializable
data class RestoreCredentialRequestData(
    val requestJson: String,
) : BaseSerializable

/**
 * responseJson: 서버로 보낼 WebAuthn 응답 JSON (생성/조회 성공 시)
 * reason: 실패 사유 코드. null이면 성공
 *   unsupported(기기/GMS 미지원), no_credential(복원 키 없음), canceled, error
 */
@Serializable
data class RestoreCredentialResultData(
    val responseJson: String? = null,
    val reason: String? = null,
    val message: String? = null,
) : BaseSerializable
