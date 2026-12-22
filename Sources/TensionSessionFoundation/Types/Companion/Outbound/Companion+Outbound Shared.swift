//
//  Companion+Outbound Shared.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 11/2/26.
//

import WatchConnectivity

// MARK: Low level

extension Companion {
    
    func send(_ operation: SyncInstruction.Outbound) {

        let dictionary = try? SyncInstruction(operation).dictionaryForm()

        guard let dictionary else { return }
        
        #if DEBUG
        WCSession.default.sendMessage(
            dictionary,
            replyHandler: nil
        )
        #else
        WCSession.default.transferUserInfo(dictionary)
        #endif
    }

    nonisolated
    func send(dictionary: [String: Any]) {

        #if DEBUG
        WCSession.default.sendMessage(
            dictionary,
            replyHandler: nil
        )
        #else
        WCSession.default.transferUserInfo(dictionary)
        #endif
    }

    func sendInstantly(
        _ operation: SyncInstruction.Outbound,
        replyHandler: (([String: Any]) -> Void)? = nil,
    ) {
        
        let dictionary = try? SyncInstruction(operation).dictionaryForm()

        guard let dictionary else { return }

        WCSession.default.sendMessage(
            dictionary,
            replyHandler: replyHandler
        )
    }
}

// MARK: Public API

public extension Companion {

    func addHistoricalWorkout(_ workout: HistoricalWorkout) {

        send(.addHistoricalWorkout(workout: workout.getDTO()))
    }

    func requestHistoricalWorkoutsHashCheck() {

        guard let workoutManager else {
            assertionFailure()
            return
        }

        let hash = workoutManager.getHistoricalWorkoutsHash()

        send(.historicalWorkoutsHashCheckRequest(hash: hash))
    }
}
