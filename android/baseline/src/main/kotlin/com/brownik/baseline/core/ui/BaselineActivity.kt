// 앱 MainActivity가 상속하는 공통 Activity: 공통 Util 초기화, 채널 등록, 권한 결과 전달 (baseline 소유)
package com.brownik.baseline.core.ui

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.engine.FlutterEngine
import com.brownik.baseline.core.channel.CommonChannel
import com.brownik.baseline.core.channel.FileChannel
import com.brownik.baseline.core.channel.FirebaseChannel
import com.brownik.baseline.core.channel.NetworkChannel
import com.brownik.baseline.core.channel.SocialChannel
import com.brownik.baseline.core.service.BaselineMessagingService
import com.brownik.baseline.core.ui.base.BaseActivity
import com.brownik.baseline.core.util.FirebaseUtil
import com.brownik.baseline.core.util.NetworkUtil
import com.brownik.baseline.core.util.PermissionUtil
import com.brownik.baseline.core.util.PreferencesUtil
import com.brownik.baseline.core.util.social.kakao.KakaoUtil
import com.brownik.baseline.core.util.social.naver.NaverUtil

abstract class BaselineActivity : BaseActivity() {

    private lateinit var commonChannel: CommonChannel
    private lateinit var networkChannel: NetworkChannel
    private lateinit var firebaseChannel: FirebaseChannel
    private lateinit var socialChannel: SocialChannel
    private lateinit var fileChannel: FileChannel

    /** 프로젝트 고유 SDK 초기화 지점. 공통 Util 초기화 후 호출된다. */
    protected open fun initProject(savedInstanceState: Bundle?) = Unit

    /** 프로젝트 고유 채널 등록 지점. 공통 채널 등록 후 호출된다. */
    protected open fun configureProjectChannels(flutterEngine: FlutterEngine) = Unit

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)

        intent.extras?.let {
            firebaseChannel.sendMessage(it.getString(BaselineMessagingService.NOTIFICATION_DATA))
        }
    }

    override fun initActivity(savedInstanceState: Bundle?) {
        super.initActivity(savedInstanceState)

        PreferencesUtil.init(getSharedPreferences(packageName, MODE_PRIVATE))
        FirebaseUtil.init(this)
        NetworkUtil.init(this)
        KakaoUtil.init(this)
        NaverUtil.init(this)

        initProject(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        commonChannel = CommonChannel(this, flutterEngine)
        networkChannel = NetworkChannel(this, flutterEngine)
        firebaseChannel = FirebaseChannel(this, flutterEngine)
        socialChannel = SocialChannel(this, flutterEngine)
        fileChannel = FileChannel(this, flutterEngine)

        configureProjectChannels(flutterEngine)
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
