//
//  DataDelegate+MigrationPlan.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 9/24/26.
//

import SwiftData

enum CurrentStore: VersionedSchema {
    
    static let versionIdentifier = Schema.Version(2, 3, 0)
    
    static var models: [any PersistentModel.Type] {
        [
            WorkoutManager.self,
            TemplateWorkout.self,
            HistoricalWorkout.self,
            Exercise.self,
            UserInfo.self,
            Exercise.Catalog.self
        ]
    }
}

enum DataDelegateMigrationPlan: SchemaMigrationPlan {
    
    static var schemas: [any VersionedSchema.Type] {
        [
            OldStore.self,
            StoreV2.self,
            StoreV2_1.self,
            StoreV2_2.self,
            StoreV2_3.self,
            CurrentStore.self
        ]
    }
    
    static var stages: [MigrationStage] {
        [
            oldStoreToStoreV2,
            storeV2ToStoreV2_1,
            storeV2_1ToStoreV2_2,
            storeV2_2ToStoreV2_3,
            storeV2_3ToCurrentStore
        ]
    }
    
    static let oldStoreToStoreV2 = MigrationStage.custom(
        fromVersion: OldStore.self,
        toVersion: StoreV2.self,
        willMigrate: { context in
            try OldStoreMigration.prepare(context)
        },
        didMigrate: { context in
            try OldStoreMigration.finish(context)
        }
    )
    
    static let storeV2ToStoreV2_1 = MigrationStage.custom(
        fromVersion: StoreV2.self,
        toVersion: StoreV2_1.self,
        willMigrate: nil,
        didMigrate: { context in
            let userInfos = try context.fetch(FetchDescriptor<StoreV2_1.UserInfo>())
            for userInfo in userInfos {
                userInfo.useAutomaticRepDetection = true
            }
            try context.save()
        }
    )
    
    static let storeV2_1ToStoreV2_2 = MigrationStage.lightweight(
        fromVersion: StoreV2_1.self,
        toVersion: StoreV2_2.self
    )
    
    static let storeV2_2ToStoreV2_3 = MigrationStage.lightweight(
        fromVersion: StoreV2_2.self,
        toVersion: StoreV2_3.self
    )
    
    static let storeV2_3ToCurrentStore = MigrationStage.custom(
        fromVersion: StoreV2_3.self,
        toVersion: CurrentStore.self,
        willMigrate: { context in
            try WorkoutSplitMigration.prepare(context)
        },
        didMigrate: nil
    )
}
