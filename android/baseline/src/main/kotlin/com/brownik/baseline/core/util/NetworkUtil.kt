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

    fun registerNetworkCallback(
        listener: ChannelListener
    ) {
        channelListener = listener
        manager?.registerDefaultNetworkCallback(networkCallback)
    }

    fun unRegisterNetworkCallback(
        listener: ChannelListener
    ) {
        channelListener = listener
        manager?.unregisterNetworkCallback(networkCallback)
    }
}