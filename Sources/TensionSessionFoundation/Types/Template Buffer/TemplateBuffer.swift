//
//  TemplateBuffer.swift
//  TensionSession
//
//  Created by Kevin Chen on 8/23/26.
//

import Foundation

@Observable
final public class TemplateBuffer {
    
    public private(set) var selection: BuildableWorkout?
    
    public private(set) var lastSetCompletion: LastSetCompletion?
    
    public let healthKitManager: HealthKitManager
    
    public init() {
        self.healthKitManager = HealthKitManager()
    }
}

@MainActor
public extension TemplateBuffer {
    
    var canSelectionBeBlindlyOverwritten: Bool {
        guard let selection else { return true }
        return selection.state == .unstarted
    }
    
    var isReadyToEvictFinishedWorkout: Bool {
        guard let selection else { return false }
        return selection.state == .ended && selection.startInstant != nil
    }
    
    func insert(_ workout: BuildableWorkout) {
        
        assert(workout.state == .unstarted)
        assert(workout.startInstant == nil)
        assert(lastSetCompletion == nil)
        
        if let selection {
            assert(selection.state == .unstarted || selection.state == .ended)
        }
        
        selection = workout
        healthKitManager.selectionDidReset()
    }
    
    func clearSelection() {
        
        if let selection {
            assert(
                selection.state == .unstarted
                || selection.state == .ended
            )
        }
        
        lastSetCompletion = nil
        selection = nil
        healthKitManager.selectionDidReset()
    }
    
    func start() {
        
        assert(lastSetCompletion == nil)
        
        guard let selection else {
            assertionFailure()
            return
        }
        
        selection.start()
        
        healthKitManager.start()
    }
    
    func pause() {
        
        guard let selection else {
            assertionFailure()
            return
        }
        
        selection.pause()
        
        healthKitManager.pause()
    }
    
    func resume() {
        
        guard let selection else {
            assertionFailure()
            return
        }
        
        selection.resume()
        
        healthKitManager.resume()
    }
    
    func end(saveWorkout: Bool) {
        
        guard let selection else {
            assertionFailure()
            return
        }
        
        lastSetCompletion = nil
        
        selection.end()
        
        healthKitManager.end(saveWorkout: saveWorkout)
    }

    func deleteUnplannedExercise(withId2 id2: UUID) {

        guard let selection else {
            assertionFailure()
            return
        }

        if lastSetCompletion?.exercise.id2 == id2 {
            lastSetCompletion = nil
        }

        selection.deleteUnplannedExercise(withId2: id2)
    }

    func updateLastSetCompletion(
        for exercise: Exercise,
        restStartInstant: Date
    ) {
        lastSetCompletion = LastSetCompletion(
            exercise: exercise,
            restStartInstant: restStartInstant
        )
    }
    
    func getAndClearLastSetCompletion(for exercise: Exercise) -> LastSetCompletion? {
        
        guard let lastSetCompletion,
              lastSetCompletion.exercise.id2 == exercise.id2 else {
            return nil
        }
        
        self.lastSetCompletion = nil
        return lastSetCompletion
    }
}
