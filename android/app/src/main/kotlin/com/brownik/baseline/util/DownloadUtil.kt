package com.brownik.baseline.util

import android.app.PendingIntent
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.os.Environment
import android.provider.MediaStore
import android.webkit.MimeTypeMap
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import com.brownik.baseline.R
import com.brownik.baseline.model.file.DownloadProgressData
import com.brownik.baseline.util.listener.ChannelListener
import java.io.BufferedInputStream
import java.net.URL
import java.util.UUID

object DownloadUtil {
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
            val resolver = context.contentResolver
            val id = getId()
            val newFileName = getAvailableFileName(context, fileName)
            val mimeType = MimeTypeMap.getSingleton().getMimeTypeFromExtension(
                newFileName.substringAfterLast(
                    '.', ""
                )
            ) ?: "application/octet-stream"

            val contentValues = ContentValues().apply {
                put(MediaStore.Files.FileColumns.DISPLAY_NAME, newFileName)
                put(MediaStore.Files.FileColumns.MIME_TYPE, mimeType)
                put(
                    MediaStore.Files.FileColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS
                )
            }

            val uri = resolver.insert(
                MediaStore.Files.getContentUri("external"), contentValues
            )
            try {
                uri?.let { fileUri ->
                    val url = URL(fileUrl)
                    val connection = url.openConnection()
                    connection.connect()

                    val fileSize = connection.contentLength
                    var downloadedSize = 0

                    resolver.openOutputStream(fileUri)?.use { outputStream ->
                        BufferedInputStream(connection.inputStream).use { inputStream ->
                            val buffer = ByteArray(4096)
                            var bytesRead: Int
                            while (inputStream.read(buffer).apply { bytesRead = this } != -1) {
                                outputStream.write(buffer, 0, bytesRead)
                                downloadedSize += bytesRead
//                                val progress =
//                                    if (fileSize > 0) (downloadedSize * 100 / fileSize) else 0
//                                callback.invoke(DownloadProgressData(progress = progress))
                            }
                            outputStream.flush()
                        }
                    }

                    val intent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(fileUri, mimeType)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                    }

                    val pendingIntent = PendingIntent.getActivity(
                        context,
                        0,
                        intent,
                        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
                    )

                    showNotification(
                        context,
                        DOWNLOAD_CHANNEL,
                        context.resources.getString(R.string.downloadComplete),
                        newFileName,
                        pendingIntent,
                        id
                    )

                    channelListener?.onSuccess(DownloadProgressData(isComplete = true))
                }
            } catch (e: Exception) {
                showNotification(
                    context,
                    DOWNLOAD_CHANNEL,
                    context.resources.getString(R.string.downloadFail),
                    newFileName,
                    null,
                    id
                )
                channelListener?.onError(R.string.downloadFail)
            }
        }
    }

    private fun getAvailableFileName(context: Context, fileName: String): String {
        var index = 1
        val extension = fileName.substringAfterLast('.', "")
        val baseName = getBaseFileName(fileName)
        var newFileName = "${baseName}.$extension"

        while (checkExistFile(context, newFileName)) {
            newFileName = "$baseName($index).$extension"
            index++
        }

        return newFileName
    }

    private fun getBaseFileName(fileName: String): String {
        val extension = fileName.substringAfterLast('.', "")
        val nameWithoutExtension = fileName.removeSuffix(".$extension")
        return nameWithoutExtension.replace(Regex("""\(\d+\)$"""), "")
    }

    private fun checkExistFile(context: Context, fileName: String): Boolean {
        val resolver = context.contentResolver
        val uri = MediaStore.Files.getContentUri("external")
        val selection = "${MediaStore.Files.FileColumns.DISPLAY_NAME} = ?"
        val selectionArgs = arrayOf(fileName)

        resolver.query(uri, null, selection, selectionArgs, null)?.use { cursor ->
            return cursor.count > 0
        }

        return false
    }
}