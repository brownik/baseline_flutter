package com.brownik.baseline.ui

import android.content.Intent
import android.os.Bundle
import dagger.hilt.android.AndroidEntryPoint
import io.flutter.embedding.engine.FlutterEngine
import com.brownik.baseline.channel.CommonChannel
import com.brownik.baseline.channel.FileChannel
import com.brownik.baseline.channel.FirebaseChannel
import com.brownik.baseline.channel.NetworkChannel
import com.brownik.baseline.channel.SocialChannel
import com.brownik.baseline.service.FCMService
import com.brownik.baseline.ui.base.BaseActivity
import com.brownik.baseline.util.FirebaseUtil
import com.brownik.baseline.util.NetworkUtil
import com.brownik.baseline.util.PermissionUtil
import com.brownik.baseline.util.PreferencesUtil
import com.brownik.baseline.util.social.kakao.KakaoUtil
import com.brownik.baseline.util.social.naver.NaverUtil

@AndroidEntryPoint
class MainActivity : BaseActivity() {

    private lateinit var commonChannel: CommonChannel
    private lateinit var networkChannel: NetworkChannel
    private lateinit var firebaseChannel: FirebaseChannel
    private lateinit var socialChannel: SocialChannel
    private lateinit var fileChannel: FileChannel

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)

        intent.extras?.let {
            firebaseChannel.sendMessage(it.getString(FCMService.NOTIFICATION_DATA))
        }
    }

    override fun initActivity(savedInstanceState: Bundle?) {
        super.initActivity(savedInstanceState)

        // FIXME 필요한 Util init
        PreferencesUtil.init(getSharedPreferences(packageName, MODE_PRIVATE))
        FirebaseUtil.init(this)
        NetworkUtil.init(this)
        KakaoUtil.init(this)
        NaverUtil.init(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        commonChannel = CommonChannel(this, flutterEngine)
        networkChannel = NetworkChannel(this, flutterEngine)
        firebaseChannel = FirebaseChannel(this, flutterEngine)
        socialChannel = SocialChannel(this, flutterEngine)
        fileChannel = FileChannel(this, flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == PermissionUtil.REQUEST_PERMISSION_RESULT_CODE) {
            commonChannel.onRequestPermissionsResult(permissions, grantResults)
        }
    }
}
