//
//  WorkoutSplitMigration.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import CryptoKit
import Foundation
import SwiftData

nonisolated enum WorkoutSplitMigration {
    
    // Runs before the old types are removed, and saves once. If it's interrupted, the store stays at `StoreV2_3` and this runs again.
    static func prepare(_ context: ModelContext) throws {
        
        for manager in try context.fetch(FetchDescriptor<StoreV2_3.WorkoutManager>()) {
            
            manager.unsortedTemplateWorkouts.append(
                contentsOf: manager.unsortedTemplates.map { templateWorkout(from: $0) }
            )
            manager.unsortedHistoricalWorkouts.append(
                contentsOf: historicalWorkouts(from: manager.unsortedHistory)
            )
        }
        
        for workout in try context.fetch(FetchDescriptor<StoreV2_3.Workout>()) {
            context.delete(workout)
        }
        
        try context.save()
    }
    
    private static func templateWorkout(from workout: StoreV2_3.Workout) -> StoreV2_3.TemplateWorkout {
        
        return StoreV2_3.TemplateWorkout(
            id2: workout.id2,
            order: workout.order,
            name: workout.name,
            exercises: workout.unsortedExercises.map { copy(of: $0) }
        )
    }
    
    private static func historicalWorkouts(from workouts: [StoreV2_3.Workout]) -> [StoreV2_3.HistoricalWorkout] {
        
        let datedWorkouts = workouts.compactMap { workout -> (workout: StoreV2_3.Workout, startInstant: Date)? in
            
            guard let startInstant = workout.startInstant else {
                print("Discarding a historical workout without a start time: \(workout.id2)")
                return nil
            }
            return (workout, startInstant)
        }
        
        var usedId2s: Set<UUID> = []
        
        return datedWorkouts
            .sorted { $0.startInstant < $1.startInstant }
            .map { workout, startInstant in
                
                var occurrence = 0
                var id2 = regeneratedId2(from: workout.id2, startInstant: startInstant, occurrence: occurrence)
                while usedId2s.insert(id2).inserted == false {
                    occurrence += 1
                    id2 = regeneratedId2(from: workout.id2, startInstant: startInstant, occurrence: occurrence)
                }
                
                return StoreV2_3.HistoricalWorkout(
                    id2: id2,
                    name: workout.name,
                    startInstant: startInstant,
                    plannedExercises: workout.unsortedExercises.map { copy(of: $0) },
                    unplannedExercises: []
                )
            }
    }
    
    // Workouts saved before 11/4/26 share their template's id2. The phone and watch migrate separately,
    // so the new id2 is derived from the workout instead of being random, or synced workouts would be duplicated.
    static func regeneratedId2(from id2: UUID, startInstant: Date, occurrence: Int) -> UUID {
        
        let seconds = Int64(startInstant.timeIntervalSinceReferenceDate.rounded(.down))
        let seed = "\(id2.uuidString)|\(seconds)|\(occurrence)"
        
        var bytes = Array(SHA256.hash(data: Data(seed.utf8)).prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x80
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
    
    private static func copy(of exercise: StoreV2_3.Exercise) -> StoreV2_3.Exercise {
        
        return StoreV2_3.Exercise(
            id2: exercise.id2,
            order: exercise.order,
            kind: exercise.kind,
            equipment: exercise.equipment,
            setsPlanned: exercise.setsPlanned,
            repsPlanned: exercise.repsPlanned,
            weightPlanned: exercise.weightPlanned,
            setDetails: exercise.setDetails
        )
    }
}
