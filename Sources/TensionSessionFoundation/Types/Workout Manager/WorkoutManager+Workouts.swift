//
//  WorkoutManager+Workouts.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
public extension WorkoutManager {
    
    func startWorkout(from template: TemplateWorkout) {
        
        selectTemplate(template)
        templateBuffer.insert(BuildableWorkout(from: template))
        templateBuffer.start()
    }
    
    @discardableResult
    func useBlankTemplate() -> BuildableWorkout {
        
        let blankWorkout = BuildableWorkout.blank()
        templateBuffer.insert(blankWorkout)
        
        return blankWorkout
    }
    
    func rememberHistoricalWorkout() -> HistoricalWorkout? {
        
        assert(templateBuffer.isReadyToEvictFinishedWorkout)
        
        guard let workout = templateBuffer.selection,
              let historicalWorkout = workout.convertToHistoricalWorkout() else {
            assertionFailure()
            return nil
        }
        
        unsortedHistoricalWorkouts.append(historicalWorkout)
        exerciseHistorian.adjust(accordingTo: historicalWorkout)
        
        templateBuffer.clearSelection()
        
        try? save()
        
        return historicalWorkout
    }
    
    func deleteHistoricalWorkout(withId2 id2: UUID) {
        
        unsortedHistoricalWorkouts.removeAll { $0.id2 == id2 }
        exerciseHistorian.clear()
        
        try? save()
    }
    
    func forgetFinishedWorkout() {
        
        assert(templateBuffer.isReadyToEvictFinishedWorkout)
        
        templateBuffer.clearSelection()
        
        try? save()
    }
}
