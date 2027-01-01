//
//  PortableAppData+Import.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import FoundationModels

extension PortableAppData {
    
    nonisolated
    enum Import {}
}

extension PortableAppData.Import {
    
    @Generable(description: "A plan for a workout.")
    nonisolated
    struct TemplateWorkout {
        
        let name: String
        
        @Guide(description: "In the order they should be done, with no exercise twice.")
        let exercises: [TemplateExercise]
    }
    
    @Generable(description: "An exercise in a plan.")
    nonisolated
    struct TemplateExercise {
        
        @Guide(description: "The exact name of an exercise in exerciseCatalog.")
        let kind: String
        
        @Guide(description: "What the exercise is done with.", .anyOf(Exercise.Equipment.allCases.map(\.rawValue)))
        let equipment: String
        
        @Guide(description: "How many sets to aim for.", .range(Sets.range))
        let setsPlanned: Int
        
        @Guide(description: "How many reps to aim for in each set.", .range(Reps.range))
        let repsPlanned: Int
        
        @Guide(description: "The weight to aim for, in steps of 0.5. Use 0 for no added weight.")
        let weightPlanned: Weight
    }
    
    @Generable(description: "A workout that was already done.")
    nonisolated
    struct HistoricalWorkout {
        
        let name: String
        
        @Guide(description: "When the workout started, like 2026-12-31T09:00:00Z. Can't be in the future.")
        let startInstant: String
        
        @Guide(description: "The exercises that were part of the plan, in order.")
        let plannedExercises: [HistoricalExercise]
        
        @Guide(description: "The exercises added during the workout, in order.")
        let unplannedExercises: [HistoricalExercise]
    }
    
    @Generable(description: "An exercise in a workout that was already done.")
    nonisolated
    struct HistoricalExercise {
        
        @Guide(description: "The exact name of an exercise in exerciseCatalog.")
        let kind: String
        
        @Guide(description: "What the exercise was done with.", .anyOf(Exercise.Equipment.allCases.map(\.rawValue)))
        let equipment: String
        
        @Guide(description: "How many sets were the goal.", .range(Sets.range))
        let setsPlanned: Int
        
        @Guide(description: "How many reps were the goal in each set.", .range(Reps.range))
        let repsPlanned: Int
        
        @Guide(description: "The weight that was the goal. Use 0 for no added weight.")
        let weightPlanned: Weight
        
        @Guide(description: "The sets that were completed, in order. Empty if the exercise wasn't done.")
        let setDetails: [CompletedSet]
    }
    
    @Generable(description: "A set that was completed.")
    nonisolated
    struct CompletedSet {
        
        @Guide(description: "How many reps were done.", .range(Reps.range))
        let repsDone: Int
        
        let weightUsed: Weight
    }
    
    @Generable(description: "A weight and its unit.")
    nonisolated
    struct Weight {
        
        @Guide(description: "The number, in the given unit.", .range(Weights.range))
        let value: Double
        
        @Guide(description: "The unit.", .anyOf(TensionSessionFoundation.Weight.Unit.allCases.map(\.rawValue)))
        let unit: String
    }
}
#endif // os(iOS)
