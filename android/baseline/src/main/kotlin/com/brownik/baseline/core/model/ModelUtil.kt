package com.brownik.baseline.core.model

import kotlinx.serialization.json.Json
import kotlinx.serialization.modules.*
import com.brownik.baseline.core.model.common.channel.ChannelReceiveData
import com.brownik.baseline.core.model.common.channel.ChannelSendData
import com.brownik.baseline.core.model.common.network.InsideNetworkData
import com.brownik.baseline.core.model.common.network.NetworkData
import com.brownik.baseline.core.model.common.network.ServerListData
import com.brownik.baseline.core.model.common.`package`.PackageInfoData
import com.brownik.baseline.core.model.common.permission.RequestPermissionData
import com.brownik.baseline.core.model.common.permission.ResultPermissionData
import com.brownik.baseline.core.model.common.preferences.PreferencesData
import com.brownik.baseline.core.model.file.DownloadProgressData
import com.brownik.baseline.core.model.file.RequestDownloadData
import com.brownik.baseline.core.model.firebase.MessagingTokenData
import com.brownik.baseline.core.model.firebase.NotificationTapData
import com.brownik.baseline.core.model.identity.RestoreCredentialRequestData
import com.brownik.baseline.core.model.identity.RestoreCredentialResultData
import com.brownik.baseline.core.model.firebase.RemoteConfigData
import com.brownik.baseline.core.model.social.SignInData
import com.brownik.baseline.core.model.social.SnsShareData
import com.brownik.baseline.core.model.social.SocialTypeData
import com.brownik.baseline.core.model.social.kakao.share.KakaoShareTemplateData
import com.brownik.baseline.core.model.social.sms.SmsShareData

val baseModule = SerializersModule {
    polymorphic(BaseSerializable::class) {
        subclass(ChannelReceiveData::class)
        subclass(ChannelSendData::class)
        subclass(InsideNetworkData::class)
        subclass(NetworkData::class)
        subclass(ServerListData::class)
        subclass(PackageInfoData::class)
        subclass(RequestPermissionData::class)
        subclass(ResultPermissionData::class)
        subclass(DownloadProgressData::class)
        subclass(RequestDownloadData::class)
        subclass(MessagingTokenData::class)
        subclass(NotificationTapData::class)
        subclass(RestoreCredentialRequestData::class)
        subclass(RestoreCredentialResultData::class)
        subclass(RemoteConfigData::class)
        subclass(SmsShareData::class)
        subclass(SnsShareData::class)
        subclass(KakaoShareTemplateData::class)
        subclass(SignInData::class)
        subclass(PreferencesData::class)
        subclass(SocialTypeData::class)
    }
}

val baseJson = Json {
    serializersModule = baseModule
    classDiscriminator = "classType"
    ignoreUnknownKeys = true
}