package com.brownik.baseline.util.listener

import com.brownik.baseline.R
import com.brownik.baseline.model.BaseSerializable

interface ChannelListener {
    fun onSuccess(data: BaseSerializable? = null)
    fun onError(error: Int? = R.string.commonError)
}