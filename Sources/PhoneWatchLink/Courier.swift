import Foundation

/// Moves letters between an iPhone app and its Watch app without losing any or handing one over twice.
///
/// There is one idea: **a letter stays on the sender's disk until the other device says it has it.**
///
/// Make exactly one courier, in your `App`'s initializer, so that it exists even when the system
/// launches the app in the background. Then call `resume()` there and each time the app becomes active.
///
/// ```swift
/// let courier = Courier<Entry>(transport: WatchConnectivityTransport()) { entry in
///     try store.insertIfAbsent(entry)
/// }
/// courier.resume()
/// try courier.send(entry)
/// ```
///
/// Letters can arrive in any order.
public final class Courier<Letter>: Sendable
where Letter: Codable & Sendable & Identifiable, Letter.ID == UUID {

    private let transport: any Transport
    private let mailroom: Mailroom
    private let save: @Sendable (Letter) throws -> Void

    /// Recursive, because `save` may send a letter.
    private let lock = NSRecursiveLock()

    /// - Parameters:
    ///   - directory: Where undelivered letters live, by default inside Application Support. It must
    ///     not be a cache or temporary directory.
    ///   - save: Stores a letter that arrived. It is called on a background thread, and must follow two rules:
    ///     1. **When it returns, the letter is on disk.** Don't start a `Task` or hop to another queue to
    ///        do the saving. If saving fails, throw, and the letter will come again.
    ///     2. **It does nothing if the letter's ID is already stored.** If the app is killed right after
    ///        saving, the same letter comes again.
    public convenience init(
        directory: URL? = nil,
        transport: any Transport,
        save: @escaping @Sendable (Letter) throws -> Void
    ) {
        let applicationSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = directory ?? applicationSupport.appending(path: "PhoneWatchLink")
        self.init(directory: directory, transport: transport, beforeStep: {}, save: save)
    }

    /// - Parameter beforeStep: Runs before every change on disk. Tests throw from it to crash there.
    init(
        directory: URL,
        transport: any Transport,
        beforeStep: @escaping @Sendable () throws -> Void,
        save: @escaping @Sendable (Letter) throws -> Void
    ) {
        self.transport = transport
        self.mailroom = Mailroom(directory: directory, beforeStep: beforeStep)
        self.save = save
    }

    /// Sends a letter. When this returns, the letter is on disk and will reach the other device
    /// eventually. If it throws, the letter was not accepted, so keep it and tell the user.
    ///
    /// A letter can't change once sent. Sending an ID that is still waiting does nothing new.
    public func send(_ letter: Letter) throws {

        try lock.withLock {
            if !mailroom.isWaiting(letter.id) {
                let encoder = PropertyListEncoder()
                encoder.outputFormat = .binary
                try mailroom.addToOutbox(encoder.encode(letter), id: letter.id)
            }
            queue(letter.id)
        }
    }

    /// Picks up where things were left: finishes letters that had arrived, and sends again whatever
    /// the other device hasn't confirmed. It is safe to call at any time.
    public func resume() {

        transport.start(
            onReady: { [weak self] in self?.catchUp() },
            onReceive: { [weak self] in self?.receive($0) }
        )
        catchUp()
    }

    /// The letters that the other device hasn't confirmed yet.
    public var waiting: [UUID] {
        lock.withLock { mailroom.waiting }
    }

    private func catchUp() {

        lock.withLock {
            for arrival in mailroom.completeArrivals {
                finish(arrival)
            }
            for id in mailroom.waiting {
                queue(id)
            }
        }
    }

    private func queue(_ id: UUID) {

        guard let body = mailroom.outboxBody(id) else { return }
        for packet in Packet.parts(of: body, id: id) {
            transport.queue(packet)
        }
    }

    /// Everything here finishes before it returns, because the system may suspend the app right after.
    private func receive(_ packet: Packet) {

        lock.withLock {
            switch packet.content {

            case .receipt:
                mailroom.removeFromOutbox(packet.id)

            case .part(let part):
                if mailroom.isDelivered(packet.id) {
                    // Our first receipt may have been lost.
                    transport.queue(Packet(id: packet.id, content: .receipt))
                    return
                }

                let arrival = Mailroom.Arrival(id: packet.id, partCount: part.count)
                do {
                    try mailroom.store(part, of: arrival)
                } catch {
                    log("Could not store a part of \(packet.id): \(error)")
                    return
                }

                if mailroom.isComplete(arrival) {
                    finish(arrival)
                }
            }
        }
    }

    /// The order matters: save, remember, and only then confirm.
    private func finish(_ arrival: Mailroom.Arrival) {

        do {
            if !mailroom.isDelivered(arrival.id) {
                let body = try mailroom.body(of: arrival)
                let letter = try PropertyListDecoder().decode(Letter.self, from: body)
                guard letter.id == arrival.id else { throw CocoaError(.coderInvalidValue) }

                try save(letter)
                try mailroom.markDelivered(arrival.id)
            }
        } catch {
            // No receipt, so the sender keeps the letter.
            log("Could not save \(arrival.id): \(error)")
            return
        }

        mailroom.discardArrivals(of: arrival.id)
        transport.queue(Packet(id: arrival.id, content: .receipt))
    }
}
