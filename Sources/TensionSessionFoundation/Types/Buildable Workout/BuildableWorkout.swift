//
//  BuildableWorkout.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@Observable
public final class BuildableWorkout {
    
    public let id2: UUID
    
    public let parentId2: UUID?
    
    public var name: String
    
    public internal(set) var state: State
    
    public internal(set) var startInstant: Date?
    
    public internal(set) var plannedExercises: [Exercise]
    
    public internal(set) var unplannedExercises: [Exercise]
    
    public var sortedExercises: [Exercise] {
        plannedExercises.sortedByOrder + unplannedExercises.sortedByOrder
    }
    
    public init(
        id2: UUID,
        parentId2: UUID?,
        name: String,
        state: State,
        startInstant: Date?,
        plannedExercises: [Exercise],
        unplannedExercises: [Exercise]
    ) {
        self.id2 = id2
        self.parentId2 = parentId2
        self.name = name
        self.state = state
        self.startInstant = startInstant
        self.plannedExercises = plannedExercises
        self.unplannedExercises = unplannedExercises
    }
    
    convenience init(from template: TemplateWorkout) {
        
        self.init(
            id2: UUID(),
            parentId2: template.id2,
            name: template.name,
            state: .unstarted,
            startInstant: nil,
            plannedExercises: template.sortedExercises.duplicated(),
            unplannedExercises: []
        )
    }
    
    static func blank() -> BuildableWorkout {
        
        return BuildableWorkout(
            id2: UUID(),
            parentId2: nil,
            name: "Blank Workout",
            state: .unstarted,
            startInstant: nil,
            plannedExercises: [],
            unplannedExercises: []
        )
    }
}
