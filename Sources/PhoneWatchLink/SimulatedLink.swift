import Foundation

/// A pretend iPhone and Watch for tests, with the faults that real devices have.
///
/// Nothing moves until you call `deliver()`, so a test decides how long each delay is. The same seed
/// always gives the same faults.
///
/// It can't prove anything about WatchConnectivity itself. That takes real devices.
public final class SimulatedLink: @unchecked Sendable {

    /// How likely each fault is for each packet, from 0 to 1.
    public struct Faults: Sendable {

        public var loss: Double
        public var duplicate: Double
        public var reorder: Double

        public init(loss: Double = 0, duplicate: Double = 0, reorder: Double = 0) {
            self.loss = loss
            self.duplicate = duplicate
            self.reorder = reorder
        }

        public static let none = Faults()
    }

    /// One device's side of the link.
    public final class End: Transport, @unchecked Sendable {

        fileprivate weak var link: SimulatedLink?
        fileprivate var isActivated = false
        fileprivate var onReady: (@Sendable () -> Void)?
        fileprivate var onReceive: (@Sendable (Packet) -> Void)?

        /// Packets that the system still has to deliver to the other device.
        fileprivate var outgoing: [Packet] = []

        public func start(
            onReady: @escaping @Sendable () -> Void,
            onReceive: @escaping @Sendable (Packet) -> Void
        ) {
            link?.lock.withLock {
                self.onReady = onReady
                self.onReceive = onReceive
            }
        }

        public func queue(_ packet: Packet) {
            link?.queue(packet, from: self)
        }

        /// Finishes activation, which on a real device happens some time after `start`.
        public func activate() {
            let onReady = link?.lock.withLock {
                isActivated = true
                return self.onReady
            }
            onReady?()
        }

        /// Ends the app. Its queue belongs to the system, so that stays.
        public func terminate() {
            link?.lock.withLock {
                isActivated = false
                onReady = nil
                onReceive = nil
            }
        }

        /// Empties the system's queue, which should never happen on a real device.
        public func loseQueue() {
            link?.lock.withLock { outgoing = [] }
        }

        /// The number of packets that the other device hasn't received.
        public var queuedCount: Int {
            link?.lock.withLock { outgoing.count } ?? 0
        }
    }

    public let phone = End()
    public let watch = End()

    public var faults: Faults {
        get { lock.withLock { _faults } }
        set { lock.withLock { _faults = newValue } }
    }

    public var isInRange: Bool {
        get { lock.withLock { _isInRange } }
        set { lock.withLock { _isInRange = newValue } }
    }

    private var _faults: Faults
    private var _isInRange = true
    private var random: SeededRandom
    fileprivate let lock = NSRecursiveLock()

    public init(seed: UInt64 = 0, faults: Faults = .none) {
        random = SeededRandom(state: seed)
        _faults = faults
        phone.link = self
        watch.link = self
    }

    /// Delivers up to `limit` packets, including any that are queued in reply.
    /// Packets for an app that isn't running stay queued.
    public func deliver(limit: Int = .max) {

        for _ in 0..<limit {
            guard let (handler, packet) = next() else { return }
            if let packet {
                handler(packet)
            }
        }
    }

    /// The packet is nil if it got lost on the way.
    private func next() -> (handler: @Sendable (Packet) -> Void, packet: Packet?)? {

        lock.withLock {
            guard _isInRange else { return nil }

            let routes = [(from: watch, to: phone), (from: phone, to: watch)].filter {
                !$0.from.outgoing.isEmpty && $0.to.onReceive != nil && $0.to.isActivated
            }
            guard let route = routes.randomElement(using: &random),
                  let handler = route.to.onReceive else { return nil }

            let index = chance(_faults.reorder) ? route.from.outgoing.indices.randomElement(using: &random)! : 0
            let packet = chance(_faults.duplicate) ? route.from.outgoing[index] : route.from.outgoing.remove(at: index)

            return (handler, chance(_faults.loss) ? nil : packet)
        }
    }

    private func queue(_ packet: Packet, from end: End) {

        lock.withLock {
            guard end.isActivated, !end.outgoing.contains(where: { $0.isSame(as: packet) }) else { return }
            end.outgoing.append(Self.serialized(packet))
        }
    }

    /// Turns the packet into data and back, as WatchConnectivity does, which has a size limit.
    private static func serialized(_ packet: Packet) -> Packet {

        guard let data = try? PropertyListSerialization.data(fromPropertyList: packet.userInfo, format: .binary, options: 0),
              data.count <= 65_536,
              let userInfo = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              let packet = Packet(userInfo: userInfo) else {
            preconditionFailure("WatchConnectivity would refuse this packet")
        }
        return packet
    }

    private func chance(_ probability: Double) -> Bool {
        probability > 0 && Double.random(in: 0..<1, using: &random) < probability
    }
}

/// SplitMix64: small, and the same on every platform.
struct SeededRandom: RandomNumberGenerator {

    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}
