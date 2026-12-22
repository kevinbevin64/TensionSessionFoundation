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
        unsortedExercises.sorted {
            $0.order < $1.order
        }
    }
    
    @Relationship(deleteRule: .cascade)
    public internal(set) var unsortedExercises: [Exercise]
    
    public init(
        id2: UUID,
        name: String,
        startInstant: Date,
        exercises: [Exercise]
    ) {
        self.id2 = id2
        self.name = name
        self.startInstant = startInstant
        self.unsortedExercises = exercises
    }
}
