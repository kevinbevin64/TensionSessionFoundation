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
        
        let exercises = workout.sortedExercises.duplicated()
        for (i, exercise) in exercises.enumerated() {
            exercise.id2 = UUID()
            exercise.order = i
        }
        
        self.init(
            id2: workout.id2,
            name: workout.name,
            startInstant: startInstant,
            exercises: exercises
        )
    }
    
    func getExerciseMatching(searchRule: ExerciseHistorian.SearchRule) -> Exercise? {
        
        return unsortedExercises.first(where: { exercise in
            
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
