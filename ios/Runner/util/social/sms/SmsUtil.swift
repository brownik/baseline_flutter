import MessageUI
import UIKit

class SmsUtil: NSObject {
    static let shared = SmsUtil()
    
    private var channelListener: ChannelListener? = nil
    
    func share(
        smsData: SmsShareData,
        listener: ChannelListener
    ) {
        self.channelListener = listener
        
        guard MFMessageComposeViewController.canSendText() else {
            listener.onError(Messages.smsNotInstallError)
            return
        }
        
        guard let controller = getTopViewController() else {
            listener.onError(Messages.commonError)
            return
        }
        
        let composeVC = MFMessageComposeViewController()
        composeVC.body = smsData.message
        // 이전에는 FlutterViewController를 delegate로 캐스팅해 항상 nil이라 작성 화면이 닫히지 않았다.
        composeVC.messageComposeDelegate = self
        
        controller.present(composeVC, animated: true)
        // Android와 동일하게 작성 화면을 연 시점에 성공으로 응답한다.
        listener.onSuccess(nil)
    }
}

extension SmsUtil: MFMessageComposeViewControllerDelegate {
    func messageComposeViewController(
        _ controller: MFMessageComposeViewController,
        didFinishWith result: MessageComposeResult
    ) {
        controller.dismiss(animated: true)
    }
}
