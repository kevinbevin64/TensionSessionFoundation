#if canImport(WatchConnectivity)
import Foundation
import WatchConnectivity

/// The real transport. It only uses `transferUserInfo`, whose queue belongs to the system: it keeps
/// going while the devices are apart and while neither app is running.
///
/// `WCSession` has a single delegate, so an app can't use this together with another one.
///
/// The Simulator doesn't deliver `transferUserInfo`. Only real devices can test this class.
public final class WatchConnectivityTransport: NSObject, Transport, @unchecked Sendable {

    // Both are guarded by `lock`.
    private var onReady: (@Sendable () -> Void)?
    private var onReceive: (@Sendable (Packet) -> Void)?
    private let lock = NSLock()

    public func start(
        onReady: @escaping @Sendable () -> Void,
        onReceive: @escaping @Sendable (Packet) -> Void
    ) {
        guard WCSession.isSupported() else { return }

        lock.withLock {
            self.onReady = onReady
            self.onReceive = onReceive
        }

        let session = WCSession.default
        if session.delegate !== self {
            session.delegate = self
        }
        if session.activationState != .activated {
            session.activate()
        }
    }

    public func queue(_ packet: Packet) {

        let session = WCSession.default
        guard WCSession.isSupported(), session.activationState == .activated else { return }

        let isQueued = session.outstandingUserInfoTransfers.contains {
            Packet(userInfo: $0.userInfo)?.isSame(as: packet) == true
        }
        if !isQueued {
            session.transferUserInfo(packet.userInfo)
        }
    }

    #if os(watchOS)
    /// Waits until the system has handed over everything that it woke the app for. Without this, the
    /// app can be suspended too early.
    ///
    /// ```swift
    /// .backgroundTask(.watchConnectivity) { await transport.receivePendingContent() }
    /// ```
    public func receivePendingContent() async {

        let session = WCSession.default
        for _ in 0..<50 {
            if session.activationState == .activated && !session.hasContentPending { return }
            guard (try? await Task.sleep(for: .milliseconds(100))) != nil else { return }
        }
    }
    #endif

    private func ready() {
        lock.withLock { onReady }?()
    }
}

extension WatchConnectivityTransport: WCSessionDelegate {

    public func session(
        _ session: WCSession,
        activationDidCompleteWith activationState: WCSessionActivationState,
        error: (any Error)?
    ) {
        if let error {
            log("Activation failed: \(error)")
        }
        if activationState == .activated {
            ready()
        }
    }

    public func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {

        guard let packet = Packet(userInfo: userInfo) else {
            log("Ignored a packet in an unknown format")
            return
        }
        lock.withLock { onReceive }?(packet)
    }

    public func session(
        _ session: WCSession,
        didFinish userInfoTransfer: WCSessionUserInfoTransfer,
        error: (any Error)?
    ) {
        // The letter is still in the outbox, so the next `resume` sends it again.
        if let error {
            log("A transfer failed: \(error)")
        }
    }

    public func sessionReachabilityDidChange(_ session: WCSession) {
        if session.isReachable {
            ready()
        }
    }

    #if os(iOS)
    public func sessionDidBecomeInactive(_ session: WCSession) {}

    /// The user switched to another Apple Watch.
    public func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    #endif
}
#endif
