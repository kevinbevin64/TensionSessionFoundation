//
//  StoreV2_2.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import SwiftData

/// Schema 2.1.0, before `Workout` was split into `TemplateWorkout` and `HistoricalWorkout`.
nonisolated enum StoreV2_2: VersionedSchema {
    
    static let versionIdentifier = Schema.Version(2, 1, 0)
    
    static var models: [any PersistentModel.Type] {
        [
            StoreV2.WorkoutManager.self,
            StoreV2.Workout.self,
            StoreV2.Exercise.self,
            UserInfo.self,
            Exercise.Catalog.self
        ]
    }
}
