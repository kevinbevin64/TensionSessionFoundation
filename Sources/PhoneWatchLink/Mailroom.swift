import Foundation

/// The courier's files. All of its state is here, so nothing is lost when the app is killed.
///
/// - `outbox/<id>`: a letter that the other device hasn't confirmed.
/// - `incoming/<id>.<part count>/<part>`: a letter that is still arriving.
/// - `delivered/<id>`: an empty file for each letter that was saved. These are never removed, so a late
///   duplicate can't bring back something the user has deleted.
struct Mailroom: Sendable {

    struct Arrival: Sendable {

        let id: UUID
        let partCount: Int

        fileprivate var name: String { "\(id.uuidString).\(partCount)" }

        fileprivate init?(name: String) {
            let pieces = name.split(separator: ".")
            guard pieces.count == 2,
                  let id = UUID(uuidString: String(pieces[0])),
                  let partCount = Int(pieces[1]) else { return nil }
            self.init(id: id, partCount: partCount)
        }

        init(id: UUID, partCount: Int) {
            self.id = id
            self.partCount = partCount
        }
    }

    private let outbox: URL
    private let incoming: URL
    private let delivered: URL
    private let beforeStep: @Sendable () throws -> Void

    init(directory: URL, beforeStep: @escaping @Sendable () throws -> Void) {
        outbox = directory.appending(path: "outbox")
        incoming = directory.appending(path: "incoming")
        delivered = directory.appending(path: "delivered")
        self.beforeStep = beforeStep
    }

    // MARK: Outbox

    var waiting: [UUID] {
        names(in: outbox).compactMap(UUID.init(uuidString:))
    }

    func isWaiting(_ id: UUID) -> Bool {
        exists(outbox.appending(path: id.uuidString))
    }

    func addToOutbox(_ body: Data, id: UUID) throws {
        try write(body, to: outbox.appending(path: id.uuidString))
    }

    func outboxBody(_ id: UUID) -> Data? {
        try? Data(contentsOf: outbox.appending(path: id.uuidString))
    }

    func removeFromOutbox(_ id: UUID) {
        remove(outbox.appending(path: id.uuidString))
    }

    // MARK: Incoming

    var completeArrivals: [Arrival] {
        names(in: incoming).compactMap(Arrival.init(name:)).filter(isComplete)
    }

    func store(_ part: Packet.Part, of arrival: Arrival) throws {
        try write(part.body, to: url(of: arrival).appending(path: String(part.index)))
    }

    func isComplete(_ arrival: Arrival) -> Bool {
        (0..<arrival.partCount).allSatisfy {
            exists(url(of: arrival).appending(path: String($0)))
        }
    }

    func body(of arrival: Arrival) throws -> Data {
        try (0..<arrival.partCount).reduce(into: Data()) { body, index in
            try body.append(Data(contentsOf: url(of: arrival).appending(path: String(index))))
        }
    }

    /// Removes every version of the letter: an app update could have changed the number of parts.
    func discardArrivals(of id: UUID) {
        for name in names(in: incoming) where Arrival(name: name)?.id == id {
            remove(incoming.appending(path: name))
        }
    }

    private func url(of arrival: Arrival) -> URL {
        incoming.appending(path: arrival.name)
    }

    // MARK: Delivered

    func isDelivered(_ id: UUID) -> Bool {
        exists(delivered.appending(path: id.uuidString))
    }

    func markDelivered(_ id: UUID) throws {
        try write(Data(), to: delivered.appending(path: id.uuidString))
    }

    // MARK: Files

    private func names(in directory: URL) -> [String] {
        (try? FileManager.default.contentsOfDirectory(atPath: directory.path(percentEncoded: false))) ?? []
    }

    private func exists(_ url: URL) -> Bool {
        FileManager.default.fileExists(atPath: url.path(percentEncoded: false))
    }

    private func write(_ data: Data, to url: URL) throws {
        try beforeStep()
        try data.writeDurably(to: url)
    }

    /// A file that couldn't be removed only causes a letter to be sent or checked again.
    private func remove(_ url: URL) {
        guard (try? beforeStep()) != nil else { return }
        try? FileManager.default.removeItem(at: url)
    }
}
