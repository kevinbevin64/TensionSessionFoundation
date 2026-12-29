//
//  StoreV2_3.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation
import SwiftData

/// Schema 2.2.0. Holds both the old and new workout types so workouts can be copied over before the old ones are removed. Every type with a relationship is a frozen copy used only here, because sharing one with another version makes SwiftData mix the two versions up and crash.
nonisolated enum StoreV2_3: VersionedSchema {
    
    static let versionIdentifier = Schema.Version(2, 2, 0)
    
    static var models: [any PersistentModel.Type] {
        [
            WorkoutManager.self,
            Workout.self,
            TemplateWorkout.self,
            HistoricalWorkout.self,
            Exercise.self,
            UserInfo.self,
            TensionSessionFoundation.Exercise.Catalog.self
        ]
    }
    
    @Model
    final class WorkoutManager {
        
        @Relationship(deleteRule: .cascade)
        var unsortedTemplates: [Workout]
        
        @Relationship(deleteRule: .cascade)
        var unsortedHistory: [Workout]
        
        @Relationship(deleteRule: .cascade)
        var unsortedTemplateWorkouts: [TemplateWorkout]
        
        @Relationship(deleteRule: .cascade)
        var unsortedHistoricalWorkouts: [HistoricalWorkout]
        
        init() {
            self.unsortedTemplates = []
            self.unsortedHistory = []
            self.unsortedTemplateWorkouts = []
            self.unsortedHistoricalWorkouts = []
        }
    }
    
    @Model
    final class TemplateWorkout {
        
        var id2: UUID
        
        var order: Int
        
        var name: String
        
        @Relationship(deleteRule: .cascade)
        var unsortedExercises: [Exercise]
        
        init(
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
    }
    
    @Model
    final class HistoricalWorkout {
        
        var id2: UUID
        
        var name: String
        
        var startInstant: Date
        
        @Relationship(deleteRule: .cascade)
        var unsortedPlannedExercises: [Exercise]
        
        @Relationship(deleteRule: .cascade)
        var unsortedUnplannedExercises: [Exercise]
        
        init(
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
    
    @Model
    final class Workout {
        
        var id2: UUID
        
        var order: Int
        
        var name: String
        
        var state: State
        
        var startInstant: Date?
        
        @Relationship(deleteRule: .cascade)
        var unsortedExercises: [Exercise]
        
        enum State: Codable {
            case unstarted
            case resumed
            case paused
            case ended
        }
        
        init(
            id2: UUID,
            order: Int,
            name: String,
            state: State,
            startInstant: Date?,
            exercises: [Exercise]
        ) {
            self.id2 = id2
            self.order = order
            self.name = name
            self.state = state
            self.startInstant = startInstant
            self.unsortedExercises = exercises
        }
    }
    
    @Model
    final class Exercise {
        
        var id2: UUID
        
        var order: Int
        
        var kind: TensionSessionFoundation.Exercise.Catalog.Kind
        
        var equipment: TensionSessionFoundation.Exercise.Equipment
        
        var setsPlanned: Int
        
        var repsPlanned: Int
        
        var weightPlanned: Weight
        
        var setDetails: [SetDetail]
        
        init(
            id2: UUID,
            order: Int,
            kind: TensionSessionFoundation.Exercise.Catalog.Kind,
            equipment: TensionSessionFoundation.Exercise.Equipment,
            setsPlanned: Int,
            repsPlanned: Int,
            weightPlanned: Weight,
            setDetails: [SetDetail]
        ) {
            self.id2 = id2
            self.order = order
            self.kind = kind
            self.equipment = equipment
            self.setsPlanned = setsPlanned
            self.repsPlanned = repsPlanned
            self.weightPlanned = weightPlanned
            self.setDetails = setDetails
        }
    }
}
