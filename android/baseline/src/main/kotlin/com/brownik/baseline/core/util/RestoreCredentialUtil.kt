// Google Play Zero-Tap Sign-In 복원용 Restore Credentials(Credential Manager) 생성·조회·삭제
// 서버 통신(옵션 발급, 응답 검증, 세션 발급)은 웹이 담당하고 앱은 키 연산만 한다.
package com.brownik.baseline.core.util

import android.content.Context
import androidx.credentials.ClearCredentialStateRequest
import androidx.credentials.CreateRestoreCredentialRequest
import androidx.credentials.CreateRestoreCredentialResponse
import androidx.credentials.CredentialManager
import androidx.credentials.GetCredentialRequest
import androidx.credentials.GetRestoreCredentialOption
import androidx.credentials.RestoreCredential
import androidx.credentials.exceptions.CreateCredentialCancellationException
import androidx.credentials.exceptions.CreateCredentialException
import androidx.credentials.exceptions.CreateCredentialProviderConfigurationException
import androidx.credentials.exceptions.GetCredentialCancellationException
import androidx.credentials.exceptions.GetCredentialException
import androidx.credentials.exceptions.GetCredentialProviderConfigurationException
import androidx.credentials.exceptions.NoCredentialException
import androidx.credentials.exceptions.restorecredential.E2eeUnavailableException
import com.brownik.baseline.core.model.identity.RestoreCredentialResultData
import java.io.File

object RestoreCredentialUtil {

    // 생성 여부 표시. 일반 SharedPreferences는 백업되어 새 기기에서 새 키 생성을 막으므로 noBackupFilesDir에 둔다.
    private const val MARKER_FILE = "restore_credential_created"

    private fun marker(context: Context) = File(context.noBackupFilesDir, MARKER_FILE)

    fun hasCreated(context: Context): Boolean = marker(context).exists()

    /** 로그인 직후 호출. 클라우드 백업(E2EE)이 안 되면 로컬(기기 간 전송) 전용으로 다시 만든다. */
    suspend fun create(context: Context, requestJson: String): RestoreCredentialResultData {
        val manager = CredentialManager.create(context)
        return try {
            val response = try {
                manager.createCredential(
                    context,
                    CreateRestoreCredentialRequest(requestJson, isCloudBackupEnabled = true)
                )
            } catch (e: E2eeUnavailableException) {
                manager.createCredential(
                    context,
                    CreateRestoreCredentialRequest(requestJson, isCloudBackupEnabled = false)
                )
            }
            marker(context).writeText("1")
            RestoreCredentialResultData(
                responseJson = (response as? CreateRestoreCredentialResponse)?.responseJson
            )
        } catch (e: CreateCredentialProviderConfigurationException) {
            RestoreCredentialResultData(reason = "unsupported", message = e.message)
        } catch (e: CreateCredentialCancellationException) {
            RestoreCredentialResultData(reason = "canceled", message = e.message)
        } catch (e: CreateCredentialException) {
            RestoreCredentialResultData(reason = "error", message = "${e.type}: ${e.message}")
        } catch (e: Exception) {
            RestoreCredentialResultData(reason = "error", message = e.toString())
        }
    }

    /** 새 기기 첫 실행(로그인 안 된 상태)에서 호출. 다른 CredentialOption과 섞으면 안 된다. */
    suspend fun get(context: Context, requestJson: String): RestoreCredentialResultData {
        val manager = CredentialManager.create(context)
        return try {
            val response = manager.getCredential(
                context,
                GetCredentialRequest(listOf(GetRestoreCredentialOption(requestJson)))
            )
            when (val credential = response.credential) {
                is RestoreCredential -> RestoreCredentialResultData(
                    responseJson = credential.authenticationResponseJson
                )

                else -> RestoreCredentialResultData(reason = "no_credential")
            }
        } catch (e: NoCredentialException) {
            RestoreCredentialResultData(reason = "no_credential")
        } catch (e: GetCredentialProviderConfigurationException) {
            RestoreCredentialResultData(reason = "unsupported", message = e.message)
        } catch (e: GetCredentialCancellationException) {
            RestoreCredentialResultData(reason = "canceled", message = e.message)
        } catch (e: GetCredentialException) {
            RestoreCredentialResultData(reason = "error", message = "${e.type}: ${e.message}")
        } catch (e: Exception) {
            RestoreCredentialResultData(reason = "error", message = e.toString())
        }
    }

    /** 로그아웃/세션 무효화 시 호출. 기본 clear만으로는 복원 키가 지워지지 않아 둘 다 지운다. */
    suspend fun clear(context: Context): RestoreCredentialResultData {
        val manager = CredentialManager.create(context)
        return try {
            manager.clearCredentialState(ClearCredentialStateRequest())
            manager.clearCredentialState(
                ClearCredentialStateRequest(ClearCredentialStateRequest.TYPE_CLEAR_RESTORE_CREDENTIAL)
            )
            marker(context).delete()
            RestoreCredentialResultData()
        } catch (e: Exception) {
            RestoreCredentialResultData(reason = "error", message = e.toString())
        }
    }
}
