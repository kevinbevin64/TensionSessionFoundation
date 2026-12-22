//
//  TemplateWorkout.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation
import SwiftData

@Model
public final class TemplateWorkout {
    
    public var id2: UUID
    
    public var order: Int
    
    public var name: String
    
    public var sortedExercises: [Exercise] {
        unsortedExercises.sorted {
            $0.order < $1.order
        }
    }
    
    @Relationship(deleteRule: .cascade)
    public internal(set) var unsortedExercises: [Exercise]
    
    public init(
        id2: UUID,
        order: Int,
        name: String,
        exercises: [Exercise]
    ) {
        self.id2 = id2
        self.order = order
        self.name = name
        self.unsortedExercises = exercises
    }
    
    public init(
        order: Int,
        name: String
    ) {
        self.id2 = UUID()
        self.order = order
        self.name = name
        self.unsortedExercises = []
    }
}
