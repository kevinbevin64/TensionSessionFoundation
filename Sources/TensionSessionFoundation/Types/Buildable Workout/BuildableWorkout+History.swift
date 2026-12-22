//
//  BuildableWorkout+History.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
extension BuildableWorkout {
    
    func convertToHistoricalWorkout() -> HistoricalWorkout? {
        
        assert(state == .ended)
        
        guard let startInstant else {
            assertionFailure()
            return nil
        }
        
        let plannedExercises = self.plannedExercises.duplicated()
        let unplannedExercises = self.unplannedExercises.duplicated()
        for exercise in plannedExercises + unplannedExercises {
            exercise.id2 = UUID()
        }
        
        return HistoricalWorkout(
            id2: id2,
            name: name,
            startInstant: startInstant,
            plannedExercises: plannedExercises,
            unplannedExercises: unplannedExercises
        )
    }
}
