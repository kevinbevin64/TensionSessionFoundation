//
//  HistoricalWorkout+Methods.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
extension HistoricalWorkout {
    
    func getExerciseMatching(searchRule: ExerciseHistorian.SearchRule) -> Exercise? {
        
        let exercises = unsortedPlannedExercises + unsortedUnplannedExercises
        
        return exercises.first(where: { exercise in
            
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
