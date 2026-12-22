//
//  HistoricalWorkout.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation
import SwiftData

@Model
public final class HistoricalWorkout {
    
    public var id2: UUID
    
    public var name: String
    
    public var startInstant: Date
    
    public var sortedExercises: [Exercise] {
        sortedPlannedExercises + sortedUnplannedExercises
    }
    
    public var sortedPlannedExercises: [Exercise] {
        unsortedPlannedExercises.sorted {
            $0.order < $1.order
        }
    }
    
    public var sortedUnplannedExercises: [Exercise] {
        unsortedUnplannedExercises.sorted {
            $0.order < $1.order
        }
    }
    
    @Relationship(deleteRule: .cascade)
    public internal(set) var unsortedPlannedExercises: [Exercise]
    
    @Relationship(deleteRule: .cascade)
    public internal(set) var unsortedUnplannedExercises: [Exercise]
    
    public init(
        id2: UUID,
        name: String,
        startInstant: Date,
        plannedExercises: [Exercise],
        unplannedExercises: [Exercise]
    ) {
        self.id2 = id2
        self.name = name
        self.startInstant = startInstant
        self.unsortedPlannedExercises = plannedExercises
        self.unsortedUnplannedExercises = unplannedExercises
    }
}
