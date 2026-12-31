//
//  DataExport.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

nonisolated
public struct DataExport: Codable, Equatable {
    
    static let workoutsPerYield = 20
    
    public let templateWorkouts: [TemplateWorkout.DTO]
    
    public let historicalWorkouts: [HistoricalWorkout.DTO]
    
    @MainActor
    public init(from workoutManager: WorkoutManager) async throws {
        
        var templateWorkouts: [TemplateWorkout.DTO] = []
        var historicalWorkouts: [HistoricalWorkout.DTO] = []
        var processedCount = 0
        
        func yieldIfNeeded() async throws {
            
            processedCount += 1
            
            if processedCount.isMultiple(of: Self.workoutsPerYield) {
                await Task.yield()
            }
            
            try Task.checkCancellation()
        }
        
        for templateWorkout in workoutManager.sortedTemplates {
            templateWorkouts.append(templateWorkout.getDTO())
            try await yieldIfNeeded()
        }
        
        for historicalWorkout in workoutManager.sortedHistory {
            historicalWorkouts.append(historicalWorkout.getDTO())
            try await yieldIfNeeded()
        }
        
        self.templateWorkouts = templateWorkouts
        self.historicalWorkouts = historicalWorkouts
    }
}
