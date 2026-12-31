//
//  WorkoutManager.swift
//  TensionSession
//
//  Created by Kevin Chen on 8/22/26.
//

import Foundation
import SwiftData

@Model
public final class WorkoutManager {
    
    @Transient
    public var sortedTemplates: [TemplateWorkout] {
        unsortedTemplateWorkouts.sorted { $0.order < $1.order }
    }
    
    @Transient
    public var sortedHistory: [HistoricalWorkout] {
        unsortedHistoricalWorkouts.sorted {
            if $0.startInstant != $1.startInstant {
                return $0.startInstant > $1.startInstant
            }
            return $0.id2.uuidString < $1.id2.uuidString
        }
    }
    
    @Relationship(deleteRule: .cascade)
    public var unsortedTemplateWorkouts: [TemplateWorkout]
    
    @Relationship(deleteRule: .cascade)
    var unsortedHistoricalWorkouts: [HistoricalWorkout]
    
    @Transient
    var save: () throws -> Void = {}
    
    @Transient
    @MainActor
    public var templateBuffer: TemplateBuffer {
        get {
            if let backingTemplateBuffer {
                return backingTemplateBuffer
            } else {
                let templateBuffer = TemplateBuffer()
                backingTemplateBuffer = templateBuffer
                return templateBuffer
            }
        }
    }
    
    @Transient
    @MainActor
    private var backingTemplateBuffer: TemplateBuffer?
    
    @Transient
    @MainActor
    public var exerciseHistorian: ExerciseHistorian {
        get {
            if let backingExerciseHistorian {
                return backingExerciseHistorian
            } else {
                let exerciseHistorian = ExerciseHistorian(workoutManager: self)
                backingExerciseHistorian = exerciseHistorian
                return exerciseHistorian
            }
        }
    }
    
    @Transient
    @MainActor
    private var backingExerciseHistorian: ExerciseHistorian?
    
    @Transient
    @MainActor
    var templateSelection: TemplateSelection {
        get {
            if let backingTemplateSelection {
                return backingTemplateSelection
            } else {
                let templateSelection = TemplateSelection()
                backingTemplateSelection = templateSelection
                return templateSelection
            }
        }
    }
    
    @Transient
    @MainActor
    private var backingTemplateSelection: TemplateSelection?
    
    init(
        templates: [TemplateWorkout],
        history: [HistoricalWorkout],
    ) {
        self.unsortedTemplateWorkouts = templates
        self.unsortedHistoricalWorkouts = history
    }
    
    init() {
        self.unsortedTemplateWorkouts = []
        self.unsortedHistoricalWorkouts = []
    }
}
