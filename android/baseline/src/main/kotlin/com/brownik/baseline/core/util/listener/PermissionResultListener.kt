package com.brownik.baseline.core.util.listener

interface PermissionResultListener {
    fun onPermissionGranted()
    fun onPermissionDenied(deniedList: List<String>)
}