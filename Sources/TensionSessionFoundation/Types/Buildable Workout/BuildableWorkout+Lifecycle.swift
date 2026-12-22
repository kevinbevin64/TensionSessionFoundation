//
//  BuildableWorkout+Lifecycle.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

public extension BuildableWorkout {
    
    func start() {
        
        assert(state == .unstarted)
        
        self.state = .resumed
        self.startInstant = Date.now
    }
    
    func pause() {
        
        assert(state == .resumed)
        
        self.state = .paused
    }
    
    func resume() {
        
        assert(state == .paused)
        
        self.state = .resumed
    }
    
    func end() {
        
        assert(state == .resumed || state == .paused)
        
        self.state = .ended
    }
}
