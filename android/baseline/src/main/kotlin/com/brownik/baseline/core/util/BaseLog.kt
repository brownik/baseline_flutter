package com.brownik.baseline.core.util

import android.util.Log

object BaseLog {
    fun v(message: Any?) = Log.v("BaseLog.Android(v)", message.toString()) // 상세 로그
    fun d(message: Any?) = Log.d("BaseLog.Android(d)", message.toString()) // 디버그 로그
    fun i(message: Any?) = Log.i("BaseLog.Android(i)", message.toString()) // 정보 로그
    fun w(message: Any?) = Log.w("BaseLog.Android(w)", message.toString()) // 경고 로그
    fun e(message: Any?) = Log.e("BaseLog.Android(e)", message.toString()) // 에러 로그
}