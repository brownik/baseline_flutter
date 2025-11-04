package com.brownik.baseline.model.social

enum class SocialData(name: String) {
    NAVER("naver"),
    KAKAO("kakao"),
    GOOGLE("google"),
    APPLE("apple");
}

val socialDataMap: Map<String, SocialData> = mapOf(
    "naver" to SocialData.NAVER,
    "kakao" to SocialData.KAKAO,
    "google" to SocialData.GOOGLE,
    "apple" to SocialData.APPLE,
)