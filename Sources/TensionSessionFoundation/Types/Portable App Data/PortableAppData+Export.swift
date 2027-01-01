//
//  PortableAppData+Export.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
public extension PortableAppData {
    
    nonisolated
    struct Export: Codable, Equatable {
        
        public typealias TemplateWorkout = TensionSessionFoundation.TemplateWorkout.DTO
        
        public typealias HistoricalWorkout = TensionSessionFoundation.HistoricalWorkout.DTO
        
        static let workoutsPerYield = 20
        
        public internal(set) var templateWorkouts: [TemplateWorkout]
        
        public internal(set) var historicalWorkouts: [HistoricalWorkout]
        
        public internal(set) var exerciseCatalog: [Exercise.Catalog.Kind]
    }
}

public extension PortableAppData.Export {
    
    @MainActor
    init(
        from workoutManager: WorkoutManager,
        catalog: Exercise.Catalog
    ) async throws {
        self.templateWorkouts = []
        self.historicalWorkouts = []
        self.exerciseCatalog = catalog.all
        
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
    }
    
    @MainActor
    private static func yieldIfNeeded(processedCount: Int) async throws {
        
        if processedCount.isMultiple(of: workoutsPerYield) {
            await Task.yield()
        }
        
        try Task.checkCancellation()
    }
}
#endif // os(iOS)
