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
        
        for templateWorkout in workoutManager.sortedTemplates {
            templateWorkouts.append(templateWorkout.getDTO())
            try await Self.yieldIfNeeded(processedCount: templateWorkouts.count)
        }
        
        for historicalWorkout in workoutManager.sortedHistory {
            historicalWorkouts.append(historicalWorkout.getDTO())
            try await Self.yieldIfNeeded(
                processedCount: templateWorkouts.count + historicalWorkouts.count
            )
        }
        
        self.templateWorkouts = templateWorkouts
        self.historicalWorkouts = historicalWorkouts
    }
    
    @MainActor
    private static func yieldIfNeeded(processedCount: Int) async throws {
        
        if processedCount.isMultiple(of: workoutsPerYield) {
            await Task.yield()
        }
        
        try Task.checkCancellation()
    }
}
