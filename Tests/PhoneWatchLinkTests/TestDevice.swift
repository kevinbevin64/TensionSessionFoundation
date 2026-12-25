import Foundation
import Synchronization
@testable import PhoneWatchLink

struct Note: Codable, Sendable, Identifiable, Equatable {

    var id = UUID()
    var text = "Lunch"
    var audio = Data()
}

struct Crash: Error {}

/// One device: a courier, an app that stores what arrives, and a disk that outlives both.
final class TestDevice: Sendable {

    struct State {

        var courier: Courier<Note>?
        var stored: [UUID: Note] = [:]
        var saveCalls = 0
        var contradictions = 0
        var isDead = false

        /// Decides, before each change on disk, what goes wrong.
        var fault: @Sendable () -> Fault? = { nil }
    }

    enum Fault {
        /// The app is killed at this point.
        case crash
        /// Only this change fails, as if the disk were full.
        case failure
    }

    let directory = FileManager.default.temporaryDirectory.appending(path: "Link-\(UUID().uuidString)")
    let end: SimulatedLink.End
    let state = Mutex(State())

    init(_ end: SimulatedLink.End) {
        self.end = end
        launch()
    }

    deinit {
        try? FileManager.default.removeItem(at: directory)
    }

    var courier: Courier<Note> { state.withLock { $0.courier! } }
    var stored: [UUID: Note] { state.withLock { $0.stored } }
    var saveCalls: Int { state.withLock { $0.saveCalls } }
    var isDead: Bool { state.withLock { $0.isDead } }

    func setFault(_ fault: @escaping @Sendable () -> Fault?) {
        state.withLock { $0.fault = fault }
    }

    func launch(activate: Bool = true) {

        state.withLock { $0.isDead = false }
        let courier = Courier<Note>(
            directory: directory,
            transport: end,
            beforeStep: { [unowned self] in try step() },
            save: { [unowned self] in try save($0) }
        )
        state.withLock { $0.courier = courier }
        courier.resume()
        if activate {
            end.activate()
        }
    }

    func kill() {
        end.terminate()
        state.withLock { $0.isDead = true }
    }

    func relaunch() {
        kill()
        launch()
    }

    private func step() throws {

        let (isDead, fault) = state.withLock { ($0.isDead, $0.fault) }
        if isDead { throw Crash() }

        switch fault() {
        case .crash:
            kill()
            throw Crash()
        case .failure:
            throw CocoaError(.fileWriteOutOfSpace)
        case nil:
            break
        }
    }

    /// What an app's `save` has to do: insert if absent, or throw.
    private func save(_ note: Note) throws {

        try step()
        state.withLock {
            $0.saveCalls += 1
            if let existing = $0.stored[note.id], existing != note { $0.contradictions += 1 }
            if $0.stored[note.id] == nil { $0.stored[note.id] = note }
        }
    }
}
