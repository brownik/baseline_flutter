import KakaoSDKTemplate
import KakaoSDKTemplate

enum TemplateType: String, Codable {
    case calendar, commerce, feed, list, location, text
}

func feedTemplate(data: KakaoShareFeedTemplateData) -> FeedTemplate {
    return FeedTemplate(
        content: getContent(data: data.content),
        itemContent: getItemContent(data: data.itemContent),
        social: getSocial(data: data.social),
        buttons: data.buttons?.map{ button in getButton(data: button)}
    )
}

func listTemplate(data: KakaoShareListTemplateData) -> ListTemplate {
    return ListTemplate(
        headerTitle: data.headerTitle,
        headerLink: getLink(data: data.headerLink),
        contents: data.contents.map{ content in getContent(data: content)},
        buttons: data.buttons?.map{ button in getButton(data: button)}
    )
}

func locationTemplate(data: KakaoShareLocationTemplateData) -> LocationTemplate {
    return LocationTemplate(
        address: data.address,
        addressTitle: data.addressTitle,
        content: getContent(data: data.content),
        social: getSocial(data: data.social)
    )
}

func commerceTemplate(data: KakaoShareCommerceTemplateData) -> CommerceTemplate{
    return CommerceTemplate(
        content: getContent(data: data.content),
        commerce: getCommerce(data: data.commerce),
        buttons: data.buttons?.map{ button in getButton(data: button)}
    )
}

func textTemplate(data: KakaoShareTextTemplateData) -> TextTemplate {
    return TextTemplate(
        text: data.text,
        link: getLink(data: data.link),
    )
}

func calendarTemplate(data: KakaoShareCalendarTemplateData) -> CalendarTemplate {
    return CalendarTemplate(
        id: data.id,
        idType: data.idType == "calendar" ? CalendarTemplate.IdType.Calendar : CalendarTemplate.IdType.Event,
        content: getContent(data: data.content),
        buttons: data.buttons?.map{ button in getButton(data: button)}
    )
}

private func getContent(data: KakaoShareTemplateContentData?) -> Content {
    return Content(
        title: data?.title,
        imageUrl: getUrl(url: data?.imageUrl),
        description: data?.description,
        link: getLink(data: data?.link)
    )
}

private func getCommerce(data: KakaoShareTemplateCommerceData?) -> CommerceDetail {
    return CommerceDetail(
        regularPrice: data!.regularPrice,
        discountPrice: data?.discountPrice,
        discountRate: data?.discountRate,
        fixedDiscountPrice: data?.fixedDiscountPrice
    )
}

private func getItemContent(data: KakaoShareTemplateItemContentData?) -> ItemContent {
    return ItemContent(
        profileText: data?.profileText,
        profileImageUrl: getUrl(url: data?.profileImageUrl),
        titleImageText: data?.titleImageText,
        titleImageUrl: getUrl(url: data?.titleImageUrl),
        titleImageCategory: data?.titleImageCategory,
        items: data?.itemList?.map{ item in getItemInfo(data: item)},
        sum: data?.sum,
        sumOp: data?.sumOp
    )
}

private func getItemInfo(data: KakaoShareTemplateItemInfoData) -> ItemInfo {
    return ItemInfo(
        item: data.item,
        itemOp: data.itemOp
    )
}

private func getSocial(data: KakaoShareTemplateSocialData?) -> Social? {
    return Social(
        likeCount: data?.commentCount,
        commentCount: data?.likeCount,
        sharedCount: data?.sharedCount
    )
}

private func getLink(data: KakaoShareTemplateLinkData?) -> Link {
    return Link(
        webUrl: getUrl(url: data?.webUrl),
        mobileWebUrl: getUrl(url: data?.mobileUrl),
        androidExecutionParams: data?.androidExecutionParams,
        iosExecutionParams: data?.iosExecutionParams
    )
}

private func getButton(data: KakaoShareTemplateButtonData?) -> Button {
    return Button(
        title: data?.title ?? "열기",
        link: getLink(data: data?.link)
    )
}

private func getUrl(url: String?) -> URL? {
    return url == nil ? nil : URL(string: url!)
}
