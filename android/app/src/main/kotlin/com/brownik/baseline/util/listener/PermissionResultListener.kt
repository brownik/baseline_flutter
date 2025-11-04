package com.brownik.baseline.util.listener

interface PermissionResultListener {
    fun onPermissionGranted()
    fun onPermissionDenied(deniedList: List<String>)
}