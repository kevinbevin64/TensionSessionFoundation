//
//  StoreV2_3.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import SwiftData

/// Schema 2.2.0. Holds both the old and new workout types so workouts can be copied over before the old ones are removed.
nonisolated enum StoreV2_3: VersionedSchema {
    
    static let versionIdentifier = Schema.Version(2, 2, 0)
    
    static var models: [any PersistentModel.Type] {
        [
            WorkoutManager.self,
            StoreV2.Workout.self,
            TemplateWorkout.self,
            HistoricalWorkout.self,
            Exercise.self,
            UserInfo.self,
            Exercise.Catalog.self
        ]
    }
    
    @Model
    final class WorkoutManager {
        
        @Relationship(deleteRule: .cascade)
        var unsortedTemplates: [StoreV2.Workout]
        
        @Relationship(deleteRule: .cascade)
        var unsortedHistory: [StoreV2.Workout]
        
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
}
