//
//  Exercise+List.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
extension [Exercise] {
    
    var sortedByOrder: [Exercise] {
        
        sorted { $0.order < $1.order }
    }
    
    var isOrderValid: Bool {
        
        for (i, exercise) in sortedByOrder.enumerated() {
            if exercise.order != i {
                return false
            }
        }
        
        return true
    }
    
    func setOrder() {
        
        for (i, exercise) in sortedByOrder.enumerated() {
            exercise.order = i
        }
    }
    
    mutating func addExercise(
        kind: Exercise.Catalog.Kind,
        equipment: Exercise.Equipment,
        setsPlanned: Int,
        repsPlanned: Int,
        weightPlanned: Weight,
        catalog: Exercise.Catalog,
        utilizedKinds: [Exercise.Catalog.Kind]
    ) throws -> Exercise {
        
        guard catalog.contains(kind.name) else {
            throw Exercise.Error.kindDoesNotExist
        }
        
        guard utilizedKinds.contains(where: { $0.name == kind.name }) == false else {
            throw Exercise.Error.kindAlreadyUtilized
        }
        
        let exercise = Exercise(
            order: count,
            kind: kind,
            equipment: equipment,
            setsPlanned: setsPlanned,
            repsPlanned: repsPlanned,
            weightPlanned: weightPlanned
        )
        
        append(exercise)
        
        return exercise
    }
    
    mutating func deleteExercise(withId2 id2: UUID) {
        
        assert(contains(where: { $0.id2 == id2 }))
        
        removeAll(where: { $0.id2 == id2 })
        setOrder()
    }
}
