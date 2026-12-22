//
//  WorkoutSplitMigrationTests.swift
//  TensionSessionFoundationTests
//
//  Created by Kevin on 12/22/26.
//

import Foundation
import SwiftData
import Testing
@testable import TensionSessionFoundation

@Suite(.serialized)
struct WorkoutSplitMigrationTests {
    
    private enum PlanUpToStoreV2_3: SchemaMigrationPlan {
        
        static var schemas: [any VersionedSchema.Type] {
            [StoreV2_2.self, StoreV2_3.self]
        }
        
        static var stages: [MigrationStage] {
            [DataDelegateMigrationPlan.storeV2_2ToStoreV2_3]
        }
    }
    
    private let start = Date(timeIntervalSinceReferenceDate: 800_000_000.25)
    
    private let templateId2 = UUID()
    
    private let exerciseId2 = UUID()
    
    @Test func movesTemplatesAndHistory() throws {
        
        let url = try makeStoreURL()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        
        try writeOldStore(at: url)
        try checkMigratedStore(at: url)
        try checkMigratedStore(at: url)
    }
    
    @Test func resumesFromTheInBetweenVersion() throws {
        
        let url = try makeStoreURL()
        defer { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        
        try writeOldStore(at: url)
        
        try autoreleasepool {
            let schema = Schema(versionedSchema: StoreV2_3.self)
            let container = try ModelContainer(
                for: schema,
                migrationPlan: PlanUpToStoreV2_3.self,
                configurations: ModelConfiguration(schema: schema, url: url)
            )
            let context = ModelContext(container)
            #expect(try context.fetchCount(FetchDescriptor<StoreV2.Workout>()) == 6)
            #expect(try context.fetchCount(FetchDescriptor<HistoricalWorkout>()) == 0)
        }
        
        try checkMigratedStore(at: url)
    }
    
    @Test func backsUpOnlyStoresFromBeforeTheSplit() throws {
        
        let url = try makeStoreURL()
        let folder = url.deletingLastPathComponent()
        defer { try? FileManager.default.removeItem(at: folder) }
        
        let backup = folder.appending(path: WorkoutSplitMigration.backupFolderName)
        let backupStore = backup.appending(path: url.lastPathComponent)
        
        try writeOldStore(at: url)
        WorkoutSplitMigration.backUpStoreIfNeeded(at: url)
        #expect(FileManager.default.fileExists(atPath: backupStore.path(percentEncoded: false)))
        
        try checkMigratedStore(at: url)
        try FileManager.default.removeItem(at: backup)
        WorkoutSplitMigration.backUpStoreIfNeeded(at: url)
        #expect(FileManager.default.fileExists(atPath: backup.path(percentEncoded: false)) == false)
    }
    
    @Test func regeneratedId2IsTheSameOnEveryDevice() {
        
        let id2 = WorkoutSplitMigration.regeneratedId2(from: templateId2, startInstant: start, occurrence: 0)
        
        #expect(id2 == WorkoutSplitMigration.regeneratedId2(from: templateId2, startInstant: start, occurrence: 0))
        #expect(id2 != WorkoutSplitMigration.regeneratedId2(from: templateId2, startInstant: start + 60, occurrence: 0))
        #expect(id2 != WorkoutSplitMigration.regeneratedId2(from: templateId2, startInstant: start, occurrence: 1))
    }
    
    private func makeStoreURL() throws -> URL {
        
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appending(path: "Test.store")
    }
    
    private func writeOldStore(at url: URL) throws {
        
        try autoreleasepool {
            
            let schema = Schema(versionedSchema: StoreV2_2.self)
            let container = try ModelContainer(
                for: schema,
                configurations: ModelConfiguration(schema: schema, url: url)
            )
            let context = ModelContext(container)
            let manager = StoreV2.WorkoutManager()
            context.insert(manager)
            
            manager.unsortedTemplates = [
                oldWorkout(id2: templateId2, order: 0, name: "Push", startInstant: nil),
                oldWorkout(id2: UUID(), order: 1, name: "Pull", startInstant: nil)
            ]
            
            // Three share the template's id2, and two of those also started in the same second.
            manager.unsortedHistory = [
                oldWorkout(id2: templateId2, order: 0, name: "Push", startInstant: start),
                oldWorkout(id2: templateId2, order: 0, name: "Push", startInstant: start + 0.5),
                oldWorkout(id2: templateId2, order: 0, name: "Push", startInstant: start + 86_400),
                oldWorkout(id2: UUID(), order: 0, name: "No Start", startInstant: nil)
            ]
            
            try context.save()
        }
    }
    
    private func oldWorkout(
        id2: UUID,
        order: Int,
        name: String,
        startInstant: Date?
    ) -> StoreV2.Workout {
        
        return StoreV2.Workout(
            id2: id2,
            order: order,
            name: name,
            state: startInstant == nil ? .unstarted : .ended,
            startInstant: startInstant,
            exercises: [
                Exercise(
                    id2: exerciseId2,
                    order: 0,
                    kind: Exercise.Catalog.Kind("Bench Press", isBuiltIn: true),
                    equipment: .barbell,
                    setsPlanned: 2,
                    repsPlanned: 8,
                    weightPlanned: Weight(100),
                    setDetails: startInstant == nil ? [] : [
                        SetDetail(repsDone: 8, weightUsed: Weight(100)),
                        SetDetail(repsDone: 7, weightUsed: Weight(100))
                    ]
                )
            ]
        )
    }
    
    private func checkMigratedStore(at url: URL) throws {
        
        try autoreleasepool {
            
            let schema = Schema(versionedSchema: CurrentStore.self)
            let container = try ModelContainer(
                for: schema,
                migrationPlan: DataDelegateMigrationPlan.self,
                configurations: ModelConfiguration(schema: schema, url: url)
            )
            let context = ModelContext(container)
            let managers = try context.fetch(FetchDescriptor<WorkoutManager>())
            #expect(managers.count == 1)
            let manager = try #require(managers.first)
            
            #expect(manager.sortedTemplates.map(\.name) == ["Push", "Pull"])
            #expect(manager.sortedTemplates.first?.id2 == templateId2)
            
            #expect(manager.sortedHistory.map(\.startInstant) == [start + 86_400, start + 0.5, start])
            #expect(Set(manager.sortedHistory.map(\.id2)).count == 3)
            #expect(manager.sortedHistory.contains(where: { $0.id2 == templateId2 }) == false)
            #expect(manager.sortedHistory.allSatisfy { $0.sortedPlannedExercises.count == 1 })
            #expect(manager.sortedHistory.allSatisfy { $0.sortedUnplannedExercises.isEmpty })
            
            let exercises = manager.sortedTemplates.flatMap(\.sortedExercises)
                + manager.sortedHistory.flatMap { $0.sortedPlannedExercises + $0.sortedUnplannedExercises }
            #expect(exercises.count == 5)
            #expect(exercises.allSatisfy { $0.id2 == exerciseId2 })
            #expect(exercises.reduce(0) { $0 + $1.setDetails.count } == 6)
            #expect(try context.fetchCount(FetchDescriptor<Exercise>()) == 5)
        }
    }
}
