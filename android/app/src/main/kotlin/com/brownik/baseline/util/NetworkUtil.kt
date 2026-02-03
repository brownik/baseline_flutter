package com.brownik.baseline.util

import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import com.brownik.baseline.model.common.network.NetworkData
import com.brownik.baseline.util.listener.ChannelListener
import java.net.Inet4Address
import kotlin.onSuccess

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
            if (available) {
                networkData.isWifi = isWifi
                channelListener?.onSuccess(networkData)
            }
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