import Network

class NetworkUtil: NSObject {
    static let shared = NetworkUtil()

    private var channelListener: ChannelListener? = nil

    private var monitor: NWPathMonitor? = nil
    private lazy var queue: DispatchQueue = {
        return DispatchQueue(label: "NetworkUtil")
    }()
    private var networkData = NetworkData(
        isWifi: false,
        address: nil
    )

    // NWPathMonitor는 cancel 후 재시작 불가. 매 start 호출마다 새 인스턴스를 만든다.
    func `init`() {
        // no-op. monitor는 startNetworkMonitor에서 lazily 생성.
    }

    func startNetworkMonitor(listener: ChannelListener) {
        self.channelListener = listener
        monitor?.cancel()
        let newMonitor = NWPathMonitor()
        newMonitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            self.networkData.isWifi = path.usesInterfaceType(.wifi)
            self.networkData.address = self.getWiFiIPAddress()
            self.channelListener?.onSuccess(self.networkData)
        }
        monitor = newMonitor
        newMonitor.start(queue: queue)
    }

    func stopNetworkMonitor() {
        monitor?.cancel()
        monitor = nil
        channelListener = nil
    }
    
    private func getWiFiIPAddress() -> String? {
        var address: String?
        
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return nil }
        
        for ptr in sequence(first: firstAddr, next: { $0.pointee.ifa_next }) {
            let interface = ptr.pointee
            // 주소가 없는 인터페이스는 ifa_addr가 nil이라 접근 시 크래시
            guard interface.ifa_addr != nil else { continue }
            
            let addrFamily = interface.ifa_addr.pointee.sa_family
            if addrFamily == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)
                if name == "en0" {
                    var addr = interface.ifa_addr.pointee
                    var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                    getnameinfo(&addr, socklen_t(interface.ifa_addr.pointee.sa_len),
                                &hostname, socklen_t(hostname.count),
                                nil, socklen_t(0), NI_NUMERICHOST)
                    address = String(cString: hostname)
                    break
                }
            }
        }
        
        freeifaddrs(ifaddr)
        return address
    }
}
