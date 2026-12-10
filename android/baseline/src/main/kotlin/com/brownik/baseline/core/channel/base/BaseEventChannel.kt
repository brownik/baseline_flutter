package com.brownik.baseline.core.channel.base

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel

abstract class BaseEventChannel(
    flutterEngine: FlutterEngine,
    private val channelName: String
) {

    private val eventChannel = EventChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        channelName,
    )

    abstract val streamHandler: BaseStreamHandler

    protected fun setupStreamHandler() {
        eventChannel.setStreamHandler(streamHandler)
    }
}