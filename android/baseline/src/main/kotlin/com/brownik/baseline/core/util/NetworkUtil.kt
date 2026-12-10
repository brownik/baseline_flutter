package com.brownik.baseline.core.util

import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import com.brownik.baseline.core.model.common.network.NetworkData
import com.brownik.baseline.core.util.listener.ChannelListener
import java.net.Inet4Address

object NetworkUtil {
    private var channelListener: ChannelListener? = null
    private var manager: ConnectivityManager? = null
    private var networkData = NetworkData(
        isWifi = false,
        address = null
    )

    fun init(context: Context) {
        manager = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
    }

    private val networkCallback = object : ConnectivityManager.NetworkCallback() {
        override fun onLinkPropertiesChanged(network: Network, linkProperties: LinkProperties) {
            super.onLinkPropertiesChanged(network, linkProperties)
            linkProperties.linkAddresses.map { it.address }
                .firstOrNull { it is Inet4Address }?.hostAddress?.let {
                    networkData.address = it
                    channelListener?.onSuccess(networkData)
                }
        }

        override fun onCapabilitiesChanged(
            network: Network,
            capabilities: NetworkCapabilities
        ) {
            super.onCapabilitiesChanged(network, capabilities)
            val available = capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            val isWifi = capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)
            networkData.isWifi = isWifi
            if (!available) {
                networkData.address = null
            }
            channelListener?.onSuccess(networkData)
        }

        // wifi 끄기 등으로 network가 사라지면 Flutter 측에도 즉시 알려야 reset 흐름 진행.
        override fun onLost(network: Network) {
            super.onLost(network)
            networkData.isWifi = false
            networkData.address = null
            channelListener?.onSuccess(networkData)
        }
    }

    // networkCallback은 싱글턴이라 엔진 재생성(restart) 시 해제 없이 다시 등록하면 예외가 난다.
    private var isRegistered = false

    fun registerNetworkCallback(
        listener: ChannelListener
    ) {
        channelListener = listener
        if (isRegistered) {
            runCatching { manager?.unregisterNetworkCallback(networkCallback) }
        }
        manager?.registerDefaultNetworkCallback(networkCallback)
        isRegistered = true
    }

    fun unRegisterNetworkCallback(
        listener: ChannelListener
    ) {
        if (isRegistered) {
            runCatching { manager?.unregisterNetworkCallback(networkCallback) }
            isRegistered = false
        }
        if (channelListener === listener) channelListener = null
    }
}