// 메인 Activity (manifest 컴포넌트, 프로젝트 패키지). 공통 동작은 BaselineActivity에 있고,
// 프로젝트 고유 SDK 초기화·채널은 initProject / configureProjectChannels를 override해 추가한다.
package com.brownik.baseline.ui

import com.brownik.baseline.core.ui.BaselineActivity
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class MainActivity : BaselineActivity()
