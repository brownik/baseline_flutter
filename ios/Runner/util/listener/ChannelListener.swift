protocol ChannelListener: AnyObject {
    func onSuccess(_ data: Codable?)
    func onError(_ error: Messages?)
}
