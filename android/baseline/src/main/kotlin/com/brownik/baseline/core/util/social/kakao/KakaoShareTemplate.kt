package com.brownik.baseline.core.util.social.kakao

import com.kakao.sdk.template.model.*
import com.brownik.baseline.core.model.social.kakao.share.item.*
import com.brownik.baseline.core.model.social.kakao.share.template.*

enum class TemplateType {
    calendar, commerce, feed, list, location, text
}

fun feedTemplate(data: KakaoShareFeedTemplateData) = FeedTemplate(
    content = getContent(data.content),
    itemContent = getItemContent(data.itemContent),
    social = getSocial(data.social),
    buttons = data.buttons?.map { getButton(it) }
)

fun listTemplate(data: KakaoShareListTemplateData) = ListTemplate(
    headerTitle = data.headerTitle,
    headerLink = getLink(data.headerLink),
    contents = data.contents.map { getContent(it) },
    buttons = data.buttons?.map { getButton(it) }
)

fun locationTemplate(data: KakaoShareLocationTemplateData) = LocationTemplate(
    address = data.address,
    addressTitle = data.addressTitle,
    content = getContent(data.content),
    social = getSocial(data.social)
)

fun commerceTemplate(data: KakaoShareCommerceTemplateData) = CommerceTemplate(
    content = getContent(data.content),
    commerce = getCommerce(data.commerce),
    buttons = data.buttons?.map { getButton(it) }
)

fun textTemplate(data: KakaoShareTextTemplateData) = TextTemplate(
    text = data.text,
    link = getLink(data.link)
)

fun calendarTemplate(data: KakaoShareCalendarTemplateData) = CalendarTemplate(
    idType = if (data.idType == "calendar") IdType.CALENDAR else IdType.EVENT,
    id = data.id,
    content = getContent(data.content),
    buttons = data.buttons?.map { getButton(it) }
)

private fun getContent(data: KakaoShareTemplateContentData?) = Content(
    title = data?.title,
    description = data?.description,
    imageUrl = data?.imageUrl,
    link = getLink(data?.link)
)

private fun getCommerce(data: KakaoShareTemplateCommerceData?) = Commerce(
    regularPrice = data?.regularPrice ?: 0,
    discountPrice = data?.discountPrice,
    discountRate = data?.discountRate,
    productName = data?.productName,
    currencyUnit = data?.currencyUnit,
    currencyUnitPosition = data?.currencyUnitPosition,
)

private fun getItemContent(data: KakaoShareTemplateItemContentData?) = ItemContent(
    profileText = data?.profileText,
    profileImageUrl = data?.profileImageUrl,
    titleImageUrl = data?.titleImageUrl,
    titleImageText = data?.titleImageText,
    titleImageCategory = data?.titleImageCategory,
    items = data?.itemList?.map { getItemInfo(it) },
    sum = data?.sum,
    sumOp = data?.sumOp
)

private fun getItemInfo(data: KakaoShareTemplateItemInfoData) = ItemInfo(
    item = data.item,
    itemOp = data.itemOp,
)

private fun getSocial(data: KakaoShareTemplateSocialData?) = Social(
    likeCount = data?.likeCount,
    sharedCount = data?.sharedCount,
    commentCount = data?.commentCount,
)

private fun getLink(data: KakaoShareTemplateLinkData?) = Link(
    webUrl = data?.webUrl,
    mobileWebUrl = data?.mobileUrl,
    androidExecutionParams = data?.androidExecutionParams,
    iosExecutionParams = data?.iosExecutionParams,
)

private fun getButton(data: KakaoShareTemplateButtonData?) = Button(
    title = data?.title ?: "열기",
    link = getLink(data?.link)
)