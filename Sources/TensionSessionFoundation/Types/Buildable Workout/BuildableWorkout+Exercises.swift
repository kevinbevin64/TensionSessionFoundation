//
//  BuildableWorkout+Exercises.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

public extension BuildableWorkout {
    
    @discardableResult
    func addExercise(
        kind: Exercise.Catalog.Kind,
        equipment: Exercise.Equipment,
        setsPlanned: Int,
        repsPlanned: Int,
        weightPlanned: Weight,
        catalog: Exercise.Catalog
    ) throws -> Exercise {
        
        return try unplannedExercises.addExercise(
            kind: kind,
            equipment: equipment,
            setsPlanned: setsPlanned,
            repsPlanned: repsPlanned,
            weightPlanned: weightPlanned,
            catalog: catalog,
            utilizedKinds: (plannedExercises + unplannedExercises).map { $0.kind }
        )
    }
    
    func deleteUnplannedExercise(withId2 id2: UUID) {
        
        unplannedExercises.deleteExercise(withId2: id2)
    }
}
