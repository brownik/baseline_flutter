func getTopViewController() -> UIViewController? {
    guard let scene = UIApplication.shared.connectedScenes
        .first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene,
          let window = scene.windows.first(where: { $0.isKeyWindow }) else {
        return nil
    }
    
    var top = window.rootViewController
    while let presented = top?.presentedViewController {
        top = presented
    }
    return top
}
