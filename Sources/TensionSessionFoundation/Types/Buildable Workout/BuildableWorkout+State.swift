//
//  BuildableWorkout+State.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

public extension BuildableWorkout {
    
    nonisolated
    enum State {
        
        case unstarted
        
        case resumed
        
        case paused
        
        case ended
    }
}
