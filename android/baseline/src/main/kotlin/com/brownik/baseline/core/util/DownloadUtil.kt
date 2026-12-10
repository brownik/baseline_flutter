package com.brownik.baseline.core.util

import android.app.PendingIntent
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.util.Log
import android.webkit.MimeTypeMap
import com.google.firebase.crashlytics.FirebaseCrashlytics
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import com.brownik.baseline.core.R
import com.brownik.baseline.core.model.file.DownloadProgressData
import com.brownik.baseline.core.util.listener.ChannelListener
import java.io.BufferedInputStream
import java.io.File
import java.io.FileOutputStream
import java.net.URL
import java.util.UUID

object DownloadUtil {
    private const val TAG = "DownloadUtil"
    private const val DOWNLOAD_CHANNEL = "NUbIZ_DOWNLOAD_CHANNEL"

    private fun getId(): Int = UUID.randomUUID().hashCode()

    private var channelListener: ChannelListener? = null

    fun fileDownload(
        context: Context,
        fileUrl: String,
        fileName: String,
        listener: ChannelListener
    ) {
        channelListener = listener
        CoroutineScope(Dispatchers.IO).launch {
            val id = getId()
            val newFileName = getAvailableFileName(context, fileName)
            val extension = newFileName.substringAfterLast('.', "")
            val mimeType = MimeTypeMap.getSingleton()
                .getMimeTypeFromExtension(extension) ?: "application/octet-stream"

            try {
                val savedPath = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    downloadViaMediaStore(context, fileUrl, newFileName, mimeType)
                } else {
                    downloadViaLegacyFs(fileUrl, newFileName, mimeType, context)
                }

                if (savedPath == null) {
                    // MediaStore.insert가 null 또는 쓰기 실패 → 레거시 경로로 재시도.
                    val fallback = downloadViaLegacyFs(fileUrl, newFileName, mimeType, context)
                    if (fallback == null) {
                        notifyFail(context, newFileName, id, "save_failed")
                        return@launch
                    }
                    notifySuccess(context, fallback.uri, fallback.displayName, mimeType, id)
                } else {
                    notifySuccess(context, savedPath.uri, savedPath.displayName, mimeType, id)
                }
            } catch (e: Exception) {
                Log.e(TAG, "fileDownload error", e)
                FirebaseCrashlytics.getInstance().recordException(e)
                notifyFail(context, newFileName, id, e.message ?: "exception")
            }
        }
    }

    private data class SavedFile(val uri: android.net.Uri, val displayName: String)

    private fun downloadViaMediaStore(
        context: Context,
        fileUrl: String,
        fileName: String,
        mimeType: String
    ): SavedFile? {
        val resolver = context.contentResolver
        val contentValues = ContentValues().apply {
            put(MediaStore.Files.FileColumns.DISPLAY_NAME, fileName)
            put(MediaStore.Files.FileColumns.MIME_TYPE, mimeType)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(
                    MediaStore.Files.FileColumns.RELATIVE_PATH,
                    Environment.DIRECTORY_DOWNLOADS
                )
                put(MediaStore.Files.FileColumns.IS_PENDING, 1)
            }
        }

        val collection = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Downloads.EXTERNAL_CONTENT_URI
        } else {
            MediaStore.Files.getContentUri("external")
        }

        val uri = resolver.insert(collection, contentValues) ?: return null

        try {
            resolver.openOutputStream(uri)?.use { output ->
                BufferedInputStream(URL(fileUrl).openConnection().getInputStream()).use { input ->
                    val buffer = ByteArray(8 * 1024)
                    var bytesRead: Int
                    while (input.read(buffer).also { bytesRead = it } != -1) {
                        output.write(buffer, 0, bytesRead)
                    }
                    output.flush()
                }
            } ?: run {
                resolver.delete(uri, null, null)
                return null
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val updateValues = ContentValues().apply {
                    put(MediaStore.Files.FileColumns.IS_PENDING, 0)
                }
                resolver.update(uri, updateValues, null, null)
            }
            return SavedFile(uri, fileName)
        } catch (e: Exception) {
            Log.w(TAG, "downloadViaMediaStore failed, will fallback", e)
            try {
                resolver.delete(uri, null, null)
            } catch (_: Exception) {
            }
            return null
        }
    }

    private fun downloadViaLegacyFs(
        fileUrl: String,
        fileName: String,
        mimeType: String,
        context: Context
    ): SavedFile? {
        return try {
            val downloadsDir =
                Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
            if (!downloadsDir.exists()) downloadsDir.mkdirs()
            val outFile = File(downloadsDir, fileName)

            URL(fileUrl).openConnection().getInputStream().use { input ->
                FileOutputStream(outFile).use { output ->
                    input.copyTo(output)
                }
            }

            // MediaScanner에 등록하여 갤러리/파일 탐색기에 노출.
            MediaScannerConnection.scanFile(
                context,
                arrayOf(outFile.absolutePath),
                arrayOf(mimeType),
                null
            )

            val uri = androidx.core.content.FileProvider.getUriForFile(
                context,
                "${context.packageName}.fileprovider",
                outFile
            )
            SavedFile(uri, fileName)
        } catch (e: Exception) {
            Log.e(TAG, "downloadViaLegacyFs failed", e)
            FirebaseCrashlytics.getInstance().recordException(e)
            null
        }
    }

    private fun notifySuccess(
        context: Context,
        uri: android.net.Uri,
        fileName: String,
        mimeType: String,
        id: Int
    ) {
        val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, mimeType)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        val pendingIntent = PendingIntent.getActivity(
            context, 0, intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
        showNotification(
            context,
            DOWNLOAD_CHANNEL,
            context.resources.getString(R.string.downloadComplete),
            fileName,
            pendingIntent,
            id
        )
        channelListener?.onSuccess(DownloadProgressData(isComplete = true))
    }

    private fun notifyFail(
        context: Context,
        fileName: String,
        id: Int,
        reason: String
    ) {
        Log.w(TAG, "download failed: $fileName reason=$reason")
        showNotification(
            context,
            DOWNLOAD_CHANNEL,
            context.resources.getString(R.string.downloadFail),
            fileName,
            null,
            id
        )
        channelListener?.onError(R.string.downloadFail)
    }

    private fun getAvailableFileName(context: Context, fileName: String): String {
        var index = 1
        val extension = fileName.substringAfterLast('.', "")
        val baseName = getBaseFileName(fileName)
        var newFileName = if (extension.isEmpty()) baseName else "$baseName.$extension"

        while (checkExistFile(context, newFileName)) {
            newFileName = if (extension.isEmpty()) {
                "$baseName($index)"
            } else {
                "$baseName($index).$extension"
            }
            index++
        }

        return newFileName
    }

    private fun getBaseFileName(fileName: String): String {
        val extension = fileName.substringAfterLast('.', "")
        val nameWithoutExtension = if (extension.isEmpty()) {
            fileName
        } else {
            fileName.removeSuffix(".$extension")
        }
        return nameWithoutExtension.replace(Regex("""\(\d+\)$"""), "")
    }

    private fun checkExistFile(context: Context, fileName: String): Boolean {
        val resolver = context.contentResolver
        val uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            MediaStore.Downloads.EXTERNAL_CONTENT_URI
        } else {
            MediaStore.Files.getContentUri("external")
        }
        val selection = "${MediaStore.Files.FileColumns.DISPLAY_NAME} = ?"
        val selectionArgs = arrayOf(fileName)

        return try {
            resolver.query(uri, null, selection, selectionArgs, null)?.use { cursor ->
                cursor.count > 0
            } ?: false
        } catch (_: Exception) {
            false
        }
    }
}
