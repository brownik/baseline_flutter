package com.brownik.baseline.core.util.listener

import com.brownik.baseline.core.R
import com.brownik.baseline.core.model.BaseSerializable

interface ChannelListener {
    fun onSuccess(data: BaseSerializable? = null)
    fun onError(error: Int? = R.string.commonError)
}