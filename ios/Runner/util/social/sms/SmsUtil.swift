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
        
        let composeVC = MFMessageComposeViewController()
        let controller = getTopViewController()
        composeVC.body = smsData.message
        composeVC.messageComposeDelegate = controller as? MFMessageComposeViewControllerDelegate
        
        controller?.present(composeVC, animated: true)
    }
}
