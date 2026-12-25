import Foundation

/// What travels between the devices: one part of a letter, or a receipt for a whole letter.
public struct Packet: Sendable, Equatable {

    enum Content: Sendable, Equatable {

        case part(Part)
        case receipt
    }

    struct Part: Sendable, Equatable {

        let index: Int
        let count: Int
        let body: Data
    }

    let id: UUID
    let content: Content
}

// MARK: Parts

extension Packet {

    /// `transferUserInfo` refuses payloads over about 65 kB. This leaves ample room for the other keys.
    static let maxPartSize = 40_000

    static func parts(of body: Data, id: UUID, maxPartSize: Int = maxPartSize) -> [Packet] {

        let count = max(1, (body.count + maxPartSize - 1) / maxPartSize)
        return (0..<count).map { index in
            let part = body.dropFirst(index * maxPartSize).prefix(maxPartSize)
            return Packet(id: id, content: .part(Part(index: index, count: count, body: Data(part))))
        }
    }

    /// Whether both are the same part of the same letter, or receipts for the same letter.
    func isSame(as other: Packet) -> Bool {

        guard id == other.id else { return false }

        return switch (content, other.content) {
        case (.receipt, .receipt): true
        case (.part(let one), .part(let two)): one.index == two.index && one.count == two.count
        default: false
        }
    }
}

// MARK: Dictionary form

extension Packet {

    /// Raise this only for a change that older versions of the app would misread.
    static let formatVersion = 1

    var userInfo: [String: Any] {

        var userInfo: [String: Any] = ["version": Self.formatVersion, "id": id.uuidString]
        if case .part(let part) = content {
            userInfo["part"] = part.index
            userInfo["partCount"] = part.count
            userInfo["body"] = part.body
        }
        return userInfo
    }

    /// Returns nil for anything it doesn't understand, such as a newer format. No receipt is sent for
    /// those, so the sender keeps the letter until this app is updated.
    init?(userInfo: [String: Any]) {

        guard userInfo["version"] as? Int == Self.formatVersion,
              let id = (userInfo["id"] as? String).flatMap(UUID.init(uuidString:)) else { return nil }

        self.id = id

        if userInfo["partCount"] == nil {
            content = .receipt
            return
        }

        guard let index = userInfo["part"] as? Int,
              let count = userInfo["partCount"] as? Int,
              let body = userInfo["body"] as? Data,
              count > 0, (0..<count).contains(index) else { return nil }

        content = .part(Part(index: index, count: count, body: body))
    }
}
