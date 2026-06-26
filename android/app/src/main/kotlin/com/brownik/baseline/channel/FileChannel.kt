package com.brownik.baseline.channel

import android.app.Activity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import com.brownik.baseline.channel.base.BaseEventChannel
import com.brownik.baseline.channel.base.BaseStreamHandler
import com.brownik.baseline.model.common.channel.ChannelReceiveData
import com.brownik.baseline.model.file.RequestDownloadData
import com.brownik.baseline.util.DownloadUtil
import com.brownik.baseline.util.extension.decodeFromString
import com.brownik.baseline.util.extension.deserialization

class FileChannel(
    private val activity: Activity,
    flutterEngine: FlutterEngine,
) : BaseEventChannel(flutterEngine, "FILE_CHANNEL") {

    override val streamHandler: BaseStreamHandler = FileChannelStreamHandler(activity)

    init {
        setupStreamHandler()
    }
}

private class FileChannelStreamHandler(private val activity: Activity) : BaseStreamHandler(activity) {

    override fun onListen(arguments: Any?, eventSink: EventChannel.EventSink?) {
        this.eventSink = eventSink
        try {
            val data = arguments.toString().decodeFromString<ChannelReceiveData>()

            when (data.key) {
                "fileDownload" -> {
                    val fileData = data.data!!.deserialization<RequestDownloadData>()
                    DownloadUtil.fileDownload(
                        activity,
                        fileData.fileUrl,
                        fileData.fileName,
                        this
                    )
                }
                else -> onError()
            }
        } catch (e: Exception) {
            onError()
        }
    }

    override fun onCancel(arguments: Any?) {}
}