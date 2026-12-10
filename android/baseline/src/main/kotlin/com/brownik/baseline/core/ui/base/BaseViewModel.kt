package com.brownik.baseline.core.ui.base

import android.app.Application
import android.content.Context
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.LiveData
import androidx.lifecycle.MutableLiveData

abstract class BaseViewModel(private val app: Application) : AndroidViewModel(app) {
    protected val applicationContext: Context
        get() = app.applicationContext

    fun <T> MutableLiveData<T>.asLiveData(): LiveData<T> = this
}