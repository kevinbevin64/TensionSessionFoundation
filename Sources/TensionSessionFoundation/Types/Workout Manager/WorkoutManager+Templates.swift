//
//  WorkoutManager+Templates.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

@MainActor
public extension WorkoutManager {
    
    var selectedTemplate: TemplateWorkout? {
        
        return unsortedTemplateWorkouts.first(where: { $0.id2 == templateSelection.id2 }) ?? sortedTemplates.first
    }
    
    func selectTemplate(_ template: TemplateWorkout) {
        
        assert(templateBuffer.canSelectionBeBlindlyOverwritten)
        
        templateBuffer.clearSelection()
        templateSelection.id2 = template.id2
    }
    
    @discardableResult
    func createNewTemplate(called name: String) -> TemplateWorkout {
        
        let newTemplate = TemplateWorkout(
            order: unsortedTemplateWorkouts.count,
            name: name
        )

        unsortedTemplateWorkouts.append(newTemplate)

        do {
            try save()
        } catch {
            print("Error: \(error)")
        }
        
        return newTemplate
    }
    
    func add(_ workout: TemplateWorkout) {
        
        workout.order = unsortedTemplateWorkouts.count

        unsortedTemplateWorkouts.append(workout)

        try? save()
    }
    
    func deleteTemplate(withId2 id2: UUID) {

        unsortedTemplateWorkouts.removeAll { $0.id2 == id2 }
        setTemplateOrder()
    }
    
    func isTemplateOrderValid() -> Bool {
        
        for (i, template) in sortedTemplates.enumerated() {
            if template.order != i {
                return false
            }
        }
        return true
    }
    
    func setTemplateOrder() {
        
        for (i, template) in sortedTemplates.enumerated() {
            template.order = i
        }
    }
}
