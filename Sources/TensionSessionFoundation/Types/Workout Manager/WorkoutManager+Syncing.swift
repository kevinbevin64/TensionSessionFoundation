//
//  WorkoutManager+Syncing.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
extension WorkoutManager {
    
    func addWorkout(_ workout: TemplateWorkout) {
        
        workout.order = unsortedTemplateWorkouts.count

        unsortedTemplateWorkouts.append(workout)

        try? save()
    }
    
    func editTemplate(accordingTo workout: TemplateWorkout) {
        
        guard let index = unsortedTemplateWorkouts.firstIndex(where: {
            $0.id2 == workout.id2
        }) else {
            return
        }
        
        let actualWorkout: TemplateWorkout = unsortedTemplateWorkouts[index]
        
        actualWorkout.order = workout.order
        actualWorkout.name = workout.name
        actualWorkout.unsortedExercises = workout.unsortedExercises
        
        try? save()
    }
    
    func deleteTemplate(_ workout: TemplateWorkout) {
        
        let id2 = workout.id2
        
        unsortedTemplateWorkouts.removeAll { $0.id2 == id2 }
        setTemplateOrder()

        try? save()
    }
    
    func addHistoricalWorkout(_ workout: HistoricalWorkout) {
        
        if unsortedHistoricalWorkouts.contains(where: { $0.id2 == workout.id2 }) == false {
            unsortedHistoricalWorkouts.append(workout)
            exerciseHistorian.adjust(accordingTo: workout)
        }
        
        try? save()
    }
    
    func overwriteTemplates(_ templates: [TemplateWorkout]) {
        
        print("Overwriting templates with \(templates.count) templates")
        
        unsortedTemplateWorkouts.removeAll()
        unsortedTemplateWorkouts.append(contentsOf: templates)
        
        try? save()
    }
}
