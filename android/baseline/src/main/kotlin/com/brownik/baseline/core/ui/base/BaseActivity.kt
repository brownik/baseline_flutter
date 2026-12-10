package com.brownik.baseline.core.ui.base

import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity

abstract class BaseActivity : FlutterFragmentActivity() {

    companion object {
        private val TAG = BaseActivity::class.java.simpleName
    }

    protected open fun initActivity(savedInstanceState: Bundle?) = Unit

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        initActivity(savedInstanceState)
    }
}