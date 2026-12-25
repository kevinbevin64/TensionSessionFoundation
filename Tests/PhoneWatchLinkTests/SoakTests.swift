import Foundation
import Synchronization
import Testing
@testable import PhoneWatchLink

final class Counter: Sendable {

    private let count = Mutex(0)

    func next() -> Int {
        count.withLock { $0 += 1; return $0 }
    }
}

/// Runs random days in the life of two devices. A failure names its seed, which replays it exactly.
@Suite struct SoakTests {

    /// Kills each device before each of its disk changes in turn, so no crash point is missed.
    @Test(arguments: 1...40)
    func survivesACrashAtEveryStep(step: Int) throws {

        for victim in ["phone", "watch"] {
            let link = SimulatedLink()
            let phone = TestDevice(link.phone), watch = TestDevice(link.watch)
            let counter = Counter()
            (victim == "phone" ? phone : watch).setFault { counter.next() == step ? .crash : nil }

            var accepted: [UUID: Note] = [:]
            for index in 0..<4 {
                let note = Note(text: "\(index)", audio: Data(repeating: UInt8(index), count: index * 30_000))
                if (try? watch.courier.send(note)) != nil { accepted[note.id] = note }
                if watch.isDead { watch.launch() }
                link.deliver()
                if phone.isDead { phone.launch() }
                if watch.isDead { watch.launch() }
            }
            for _ in 0..<2 {
                watch.courier.resume()
                link.deliver()
                if phone.isDead { phone.launch() }
                if watch.isDead { watch.launch() }
            }

            #expect(phone.stored == accepted, "\(victim) crashed at step \(step)")
            #expect(watch.courier.waiting.isEmpty)
        }
    }

    @Test(arguments: 0..<300 as Range<UInt64>)
    func losesNothingAndRepeatsNothing(seed: UInt64) throws {

        var random = SeededRandom(state: seed &* 7_919)
        let link = SimulatedLink(seed: seed, faults: .init(
            loss: .random(in: 0...0.4, using: &random),
            duplicate: .random(in: 0...0.4, using: &random),
            reorder: .random(in: 0...1, using: &random)
        ))
        let devices = [TestDevice(link.phone), TestDevice(link.watch)]

        for (index, device) in devices.enumerated() {
            let faults = Mutex(SeededRandom(state: seed &* 31 &+ UInt64(index)))
            device.setFault {
                switch faults.withLock({ Int.random(in: 0..<100, using: &$0) }) {
                case 0..<4: .crash
                case 4..<8: .failure
                default: nil
                }
            }
        }

        // What each device has accepted for the other.
        var accepted: [[UUID: Note]] = [[:], [:]]

        for _ in 0..<120 {
            let index = Int.random(in: 0...1, using: &random)
            let device = devices[index]

            switch Int.random(in: 0..<10, using: &random) {
            case 0...2 where !device.isDead:
                let size = Int.random(in: 0..<10, using: &random) == 0 ? 90_000 : 100
                let note = Note(text: "\(size)", audio: Data(repeating: UInt8.random(in: 0...255, using: &random), count: size))
                if (try? device.courier.send(note)) != nil { accepted[index][note.id] = note }
            case 3...6: link.deliver(limit: Int.random(in: 1...6, using: &random))
            case 7: link.isInRange.toggle()
            case 8 where !device.isDead: device.courier.resume()
            case 9:
                device.kill()
                if Bool.random(using: &random) { device.end.loseQueue() }
            default: break
            }
            if device.isDead, Bool.random(using: &random) { device.launch() }

            // At every moment, each letter is waiting at the sender or stored at the receiver.
            for sender in 0...1 {
                let safe = Set(devices[sender].courier.waiting).union(devices[1 - sender].stored.keys)
                #expect(safe.isSuperset(of: accepted[sender].keys), "Lost a letter, seed \(seed)")
            }
        }

        // The faults end, and both people come home.
        link.isInRange = true
        link.faults = .none
        for device in devices {
            device.setFault { nil }
            device.relaunch()
        }
        link.deliver()

        for sender in 0...1 {
            let receiver = devices[1 - sender]
            #expect(devices[sender].courier.waiting.isEmpty, "Stuck, seed \(seed)")
            // A send that crashed right after writing may still arrive. It has never been reported
            // as sent, so it's extra but not a duplicate.
            for (id, note) in accepted[sender] {
                #expect(receiver.stored[id] == note, "Seed \(seed)")
            }
            #expect(receiver.state.withLock { $0.contradictions } == 0)
            // A letter is only handed over again if the app died or failed between saving and remembering.
            #expect(receiver.saveCalls >= receiver.stored.count)
        }
    }
}
