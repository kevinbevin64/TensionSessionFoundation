//
//  TemplateWorkout+Exercises.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
public extension TemplateWorkout {
    
    @discardableResult
    func addExercise(
        kind: Exercise.Catalog.Kind,
        equipment: Exercise.Equipment,
        setsPlanned: Int,
        repsPlanned: Int,
        weightPlanned: Weight,
        catalog: Exercise.Catalog
    ) throws -> Exercise {
        
        return try unsortedExercises.addExercise(
            kind: kind,
            equipment: equipment,
            setsPlanned: setsPlanned,
            repsPlanned: repsPlanned,
            weightPlanned: weightPlanned,
            catalog: catalog,
            utilizedKinds: sortedExercises.map { $0.kind }
        )
    }
    
    func deleteExercise(withId2 id2: UUID) {
        
        unsortedExercises.deleteExercise(withId2: id2)
    }
    
    func isOrderValid() -> Bool {
        
        return unsortedExercises.isOrderValid
    }
    
    func setOrder() {
        
        unsortedExercises.setOrder()
    }
}
