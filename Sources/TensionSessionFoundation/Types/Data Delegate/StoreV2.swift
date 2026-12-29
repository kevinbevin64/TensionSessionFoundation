//
//  StoreV2.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 9/25/26.
//

import Foundation
import SwiftData

/// Schema 2.0.0, before `UserInfo.useAutomaticRepDetection`. `WorkoutManager`, `Workout` and `Exercise` are frozen copies shared by later versions.
nonisolated enum StoreV2: VersionedSchema {
    
    static let versionIdentifier = Schema.Version(2, 0, 0)
    
    static var models: [any PersistentModel.Type] {
        [
            WorkoutManager.self,
            Workout.self,
            Exercise.self,
            UserInfo.self,
            TensionSessionFoundation.Exercise.Catalog.self
        ]
    }
    
    @Model
    final class UserInfo {
        
        var restSeconds: Int
        
        var hasLearnedTimeKeeper: Bool
        
        var hasWatchCompletedInitialSync: Bool
        
        init(
            restSeconds: Int = 120,
            hasLearnedTimeKeeper: Bool = false,
            hasWatchCompletedInitialSync: Bool = false
        ) {
            self.restSeconds = restSeconds
            self.hasLearnedTimeKeeper = hasLearnedTimeKeeper
            self.hasWatchCompletedInitialSync = hasWatchCompletedInitialSync
        }
    }
    
    @Model
    final class WorkoutManager {
        
        @Relationship(deleteRule: .cascade)
        var unsortedTemplates: [Workout]
        
        @Relationship(deleteRule: .cascade)
        var unsortedHistory: [Workout]
        
        init() {
            self.unsortedTemplates = []
            self.unsortedHistory = []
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
