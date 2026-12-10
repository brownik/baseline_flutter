class FileUtil: NSObject, UIDocumentInteractionControllerDelegate {
    static let shared = FileUtil()
    
    private var documentController: UIDocumentInteractionController?
    
    func openFile(filePath: String, from viewController: UIViewController? = nil) {
        let fileURL = URL(fileURLWithPath: filePath)
        documentController = UIDocumentInteractionController(url: fileURL)
        documentController?.delegate = self
        
        let presentingVC = viewController ?? getTopViewController()
        if presentingVC != nil {
            documentController?.presentPreview(animated: true)
        } else {
            print("파일을 열 수 없습니다.")
        }
    }
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return getTopViewController() ?? UIViewController()
    }
    
    private func getTopViewController() -> UIViewController? {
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
}
