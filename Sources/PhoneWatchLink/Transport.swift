/// Carries packets to the other device. It may delay, repeat, reorder or even drop them:
/// `Courier` handles all of that.
///
/// Use `WatchConnectivityTransport` in the app, and `SimulatedLink` in tests.
public protocol Transport: Sendable {

    /// Starts receiving. Calling it again does no harm.
    /// - Parameters:
    ///   - onReady: Called each time packets can start, or start again, to be queued.
    ///   - onReceive: Called for each packet that arrives, on any thread. The packet counts as
    ///     received once this returns.
    func start(
        onReady: @escaping @Sendable () -> Void,
        onReceive: @escaping @Sendable (Packet) -> Void
    )

    /// Hands a packet to the system to deliver when it can. It does nothing if the same packet is
    /// already queued, or if the transport isn't ready.
    func queue(_ packet: Packet)
}
