import Foundation
import Testing
@testable import PhoneWatchLink

@Suite struct PacketTests {

    let id = UUID()

    @Test func survivesItsDictionaryForm() {

        let receipt = Packet(id: id, content: .receipt)
        let part = Packet(id: id, content: .part(.init(index: 1, count: 3, body: Data([1, 2, 3]))))
        #expect(Packet(userInfo: receipt.userInfo) == receipt)
        #expect(Packet(userInfo: part.userInfo) == part)
    }

    /// Anything not understood must be ignored. Treating it as a receipt would lose a letter.
    @Test func rejectsWhatItDoesNotUnderstand() {

        let part = Packet(id: id, content: .part(.init(index: 0, count: 2, body: Data()))).userInfo
        let changes: [(String, Any?)] = [
            ("version", 2), ("version", nil), ("id", "x"), ("id", nil), ("part", 2), ("part", -1),
            ("part", nil), ("partCount", 0), ("partCount", "2"), ("body", nil), ("body", "x"),
        ]
        for (key, value) in changes {
            var userInfo = part
            userInfo[key] = value
            #expect(Packet(userInfo: userInfo) == nil, "\(key) = \(String(describing: value))")
        }
        #expect(Packet(userInfo: [:]) == nil)
        #expect(Packet(userInfo: ["type": "someOtherMessage"]) == nil)
    }

    /// The format that is installed on devices. If this fails, letters in flight during an update break.
    @Test func versionOneFormatIsFrozen() {

        let id = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        #expect(Packet(userInfo: ["version": 1, "id": id.uuidString])
            == Packet(id: id, content: .receipt))
        #expect(Packet(userInfo: ["version": 1, "id": id.uuidString, "part": 0, "partCount": 1, "body": Data([9])])
            == Packet(id: id, content: .part(.init(index: 0, count: 1, body: Data([9])))))
    }

    @Test func differentPacketsAreNotTheSame() {

        let packets = [
            Packet(id: id, content: .receipt),
            Packet(id: id, content: .part(.init(index: 0, count: 2, body: Data()))),
            Packet(id: id, content: .part(.init(index: 1, count: 2, body: Data()))),
            Packet(id: id, content: .part(.init(index: 0, count: 1, body: Data()))),
            Packet(id: UUID(), content: .receipt),
        ]
        for (i, one) in packets.enumerated() {
            for (j, two) in packets.enumerated() {
                #expect(one.isSame(as: two) == (i == j))
            }
        }
    }
}
