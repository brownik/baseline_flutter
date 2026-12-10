// FCM 수신 서비스 (manifest 컴포넌트, 프로젝트 패키지). 공통 처리는 BaselineMessagingService에 있다.
package com.brownik.baseline.service

import com.brownik.baseline.core.service.BaselineMessagingService
import com.brownik.baseline.ui.MainActivity

class FCMService : BaselineMessagingService() {
    override val launchActivity = MainActivity::class.java
}
