protocol PermissionResultListener: AnyObject {
    func onPermissionGranted()
    func onPermissionDenied(_ deniedList: [String])
}
