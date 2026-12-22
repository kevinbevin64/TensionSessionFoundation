//
//  HistoricalWorkout+Methods.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
extension HistoricalWorkout {
    
    convenience init?(from workout: BuildableWorkout) {
        
        assert(workout.state == .ended)
        
        guard let startInstant = workout.startInstant else {
            assertionFailure()
            return nil
        }
        
        let plannedExercises = workout.plannedExercises.duplicated()
        let unplannedExercises = workout.unplannedExercises.duplicated()
        for exercise in plannedExercises + unplannedExercises {
            exercise.id2 = UUID()
        }
        
        self.init(
            id2: workout.id2,
            name: workout.name,
            startInstant: startInstant,
            plannedExercises: plannedExercises,
            unplannedExercises: unplannedExercises
        )
    }
    
    func getExerciseMatching(searchRule: ExerciseHistorian.SearchRule) -> Exercise? {
        
        return sortedExercises.first(where: { exercise in
            
            guard (exercise.kind == searchRule.kind
                   && exercise.setDetails.isEmpty == false
            ) else {
                return false
            }
            
            if case .required(let equipment) = searchRule.equipmentMatchingRule {
                return exercise.equipment == equipment
            } else {
                return true
            }
        })
    }
}
