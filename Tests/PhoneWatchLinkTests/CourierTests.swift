import Foundation
import Testing
@testable import PhoneWatchLink

@Suite struct CourierTests {

    let link = SimulatedLink()
    let phone: TestDevice
    let watch: TestDevice

    init() {
        phone = TestDevice(link.phone)
        watch = TestDevice(link.watch)
    }

    @Test func deliversWithoutAnyResume() throws {

        let note = Note()
        try watch.courier.send(note)
        #expect(watch.courier.waiting == [note.id])

        link.deliver()
        #expect(phone.stored == [note.id: note])
        #expect(watch.courier.waiting.isEmpty)
        #expect(phone.saveCalls == 1)
    }

    @Test func worksInBothDirectionsAtOnce() throws {

        let fromWatch = Note(text: "Watch"), fromPhone = Note(text: "Phone")
        try watch.courier.send(fromWatch)
        try phone.courier.send(fromPhone)
        link.deliver()

        #expect(phone.stored == [fromWatch.id: fromWatch])
        #expect(watch.stored == [fromPhone.id: fromPhone])
        #expect(watch.courier.waiting.isEmpty && phone.courier.waiting.isEmpty)
    }

    @Test func keepsSeveralLettersWhileOutOfRange() throws {

        link.isInRange = false
        let notes = (0..<10).map { Note(text: "\($0)") }
        for note in notes { try watch.courier.send(note) }
        link.deliver()
        #expect(phone.stored.isEmpty)
        #expect(Set(watch.courier.waiting) == Set(notes.map(\.id)))

        link.isInRange = true
        link.deliver()
        #expect(Set(phone.stored.keys) == Set(notes.map(\.id)))
        #expect(watch.courier.waiting.isEmpty)
    }

    @Test func waitsForAnAppThatIsNotRunning() throws {

        phone.kill()
        let note = Note()
        try watch.courier.send(note)
        link.deliver()
        #expect(watch.courier.waiting == [note.id])

        phone.launch()
        link.deliver()
        #expect(phone.stored == [note.id: note])
        #expect(watch.courier.waiting.isEmpty)
    }

    @Test func survivesRestartsEvenIfTheSystemForgetsItsQueue() throws {

        link.isInRange = false
        let note = Note()
        try watch.courier.send(note)
        watch.kill()
        link.watch.loseQueue()
        watch.launch()
        phone.relaunch()

        link.isInRange = true
        link.deliver()
        #expect(phone.stored == [note.id: note])
        #expect(watch.courier.waiting.isEmpty)
    }

    @Test func sendingBeforeActivationWorks() throws {

        watch.kill()
        watch.launch(activate: false)
        let note = Note()
        try watch.courier.send(note)
        #expect(link.watch.queuedCount == 0)

        link.watch.activate()
        link.deliver()
        #expect(phone.stored == [note.id: note])
    }

    @Test func resumingDoesNotQueueTwice() throws {

        link.isInRange = false
        try watch.courier.send(Note(audio: Data(count: 100_000)))
        for _ in 0..<5 { watch.courier.resume() }
        #expect(link.watch.queuedCount == 3)
    }

    @Test func aLostReceiptIsSentAgain() throws {

        let note = Note()
        try watch.courier.send(note)
        link.deliver(limit: 1)
        link.phone.loseQueue()
        #expect(watch.courier.waiting == [note.id])

        watch.courier.resume()
        link.deliver()
        #expect(watch.courier.waiting.isEmpty)
        #expect(phone.saveCalls == 1)
    }

    @Test func aFailedSaveIsNotConfirmedAndIsRetried() throws {

        // The phone's second step is the app's own save. Only that one fails.
        let steps = Counter()
        phone.setFault { steps.next() == 2 ? .failure : nil }
        let note = Note()
        try watch.courier.send(note)
        link.deliver()
        #expect(phone.stored.isEmpty)
        #expect(watch.courier.waiting == [note.id])

        phone.setFault { nil }
        watch.courier.resume()
        link.deliver()
        #expect(phone.stored == [note.id: note])
        #expect(watch.courier.waiting.isEmpty)
    }

    @Test func aFailedSendThrowsAndLeavesNothingBehind() {

        watch.setFault { .failure }
        #expect(throws: (any Error).self) { try watch.courier.send(Note()) }
        #expect(watch.courier.waiting.isEmpty)
        link.deliver()
        #expect(phone.stored.isEmpty)
    }

    /// The user deletes a record, and then a duplicate of its letter turns up.
    @Test func aLateDuplicateDoesNotBringBackADeletedRecord() throws {

        let note = Note()
        try watch.courier.send(note)
        link.deliver()
        phone.state.withLock { $0.stored = [:] }

        try watch.courier.send(note)
        link.deliver()
        #expect(phone.stored.isEmpty)
        #expect(watch.courier.waiting.isEmpty)
    }

    @Test func aWaitingLetterCannotChange() throws {

        let note = Note(audio: Data(repeating: 1, count: 90_000))
        try watch.courier.send(note)

        // Half of it arrives. A changed second half must not be joined to it.
        link.deliver(limit: 1)
        link.watch.loseQueue()
        try watch.courier.send(Note(id: note.id, text: "Lunch", audio: Data(repeating: 2, count: 90_000)))
        link.deliver()
        #expect(phone.stored == [note.id: note])
    }

    @Test(arguments: [0, 1, 39_000, 40_000, 40_001, 250_000])
    func carriesAudioOfAnySize(size: Int) throws {

        let note = Note(audio: Data((0..<size).map { UInt8(truncatingIfNeeded: $0 &* 31) }))
        try watch.courier.send(note)
        link.deliver()
        #expect(phone.stored == [note.id: note])
        #expect(watch.courier.waiting.isEmpty)
    }

    @Test func aHalfArrivedLetterContinuesAfterARestart() throws {

        let note = Note(audio: Data(repeating: 7, count: 150_000))
        try watch.courier.send(note)
        link.deliver(limit: 2)
        #expect(phone.stored.isEmpty)

        phone.relaunch()
        link.deliver()
        #expect(phone.stored == [note.id: note])
    }

    /// Every part arrived, but saving failed. The phone finishes on its own, without the Watch.
    @Test func aCompleteArrivalIsFinishedOnResume() throws {

        let steps = Counter()
        phone.setFault { steps.next() == 2 ? .crash : nil }
        let note = Note()
        try watch.courier.send(note)
        link.deliver()
        #expect(phone.isDead && phone.stored.isEmpty)

        phone.setFault { nil }
        link.watch.loseQueue()
        phone.launch()
        #expect(phone.stored == [note.id: note])
    }

    @Test func manyThreadsAtOnce() async throws {

        let notes = (0..<200).map { Note(text: "\($0)", audio: Data(count: 1_000 * ($0 % 90))) }
        await withTaskGroup(of: Void.self) { group in
            for note in notes {
                group.addTask { try? watch.courier.send(note) }
            }
            for _ in 0..<20 {
                group.addTask { watch.courier.resume() }
                group.addTask { phone.courier.resume() }
                group.addTask { link.deliver(limit: 40) }
            }
        }
        link.deliver()

        #expect(phone.stored == Dictionary(uniqueKeysWithValues: notes.map { ($0.id, $0) }))
        #expect(phone.saveCalls == notes.count)
        #expect(watch.courier.waiting.isEmpty)
    }
}
