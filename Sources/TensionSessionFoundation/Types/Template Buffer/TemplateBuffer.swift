//
//  TemplateBuffer.swift
//  TensionSession
//
//  Created by Kevin Chen on 8/23/26.
//

import Foundation

@Observable
final public class TemplateBuffer {
    
    public private(set) var selection: Selection?
    
    public private(set) var lastSetCompletion: LastSetCompletion?
    
    public let healthKitManager: HealthKitManager
    
    var onInsertion: (UUID) -> Void
    
    var onEmptying: () -> Void
    
    public init(
        onInsertion: @escaping (UUID) -> Void,
        onEmptying: @escaping () -> Void
    ) {
        self.healthKitManager = HealthKitManager()
        self.onInsertion = onInsertion
        self.onEmptying = onEmptying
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
        return selection.state == .ended && selection.buildableWorkout?.startInstant != nil
    }
    
    func insert(_ template: TemplateWorkout) {
        
        insert(.template(template))
        onInsertion(template.id2)
    }
    
    func insert(_ workout: BuildableWorkout) {
        
        assert(workout.state == .unstarted)
        assert(workout.startInstant == nil)
        
        insert(.buildable(workout))
    }
    
    private func insert(_ newSelection: Selection) {
        
        assert(lastSetCompletion == nil)
        
        if let selection {
            assert(selection.state == .unstarted || selection.state == .ended)
        }
        
        selection = newSelection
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
        onEmptying()
    }
    
    func start() {
        
        assert(lastSetCompletion == nil)
        
        guard let selection else {
            assertionFailure()
            return
        }
        
        let workout: BuildableWorkout = {
            switch selection {
            case .template(let template): return BuildableWorkout(from: template)
            case .buildable(let workout): return workout
            }
        }()
        
        workout.start()
        self.selection = .buildable(workout)
        healthKitManager.start()
    }
    
    func pause() {
        
        guard let workout = selection?.buildableWorkout else {
            assertionFailure()
            return
        }
        
        workout.pause()
        
        healthKitManager.pause()
    }
    
    func resume() {
        
        guard let workout = selection?.buildableWorkout else {
            assertionFailure()
            return
        }
        
        workout.resume()
        
        healthKitManager.resume()
    }
    
    func end(saveWorkout: Bool) {
        
        guard let workout = selection?.buildableWorkout else {
            assertionFailure()
            return
        }
        
        lastSetCompletion = nil
        
        workout.end()
        
        healthKitManager.end(saveWorkout: saveWorkout)
    }

    func deleteExercise(withId2 id2: UUID) {

        guard let selection else {
            assertionFailure()
            return
        }

        if lastSetCompletion?.exercise.id2 == id2 {
            lastSetCompletion = nil
        }

        switch selection {
        case .template(let template): template.deleteExercise(withId2: id2)
        case .buildable(let workout): workout.deleteExercise(withId2: id2)
        }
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
