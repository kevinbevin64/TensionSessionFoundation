//
//  WorkoutManager+Methods.swift
//  TensionSession
//
//  Created by Kevin Chen on 8/22/26.
//

import CryptoKit
import Foundation

@MainActor
public extension WorkoutManager {
    
    @discardableResult
    func createNewTemplate(called name: String) -> TemplateWorkout {
        
        let newTemplate = TemplateWorkout(
            order: unsortedTemplateWorkouts.count,
            name: name
        )

        unsortedTemplateWorkouts.append(newTemplate)

        if templateBuffer.selection == nil {
            templateBuffer.insert(newTemplate)
        }
        
        do {
            try save()
        } catch {
            print("Error: \(error)")
        }
        
        return newTemplate
    }
    
    @discardableResult
    func useBlankTemplate() -> BuildableWorkout {
        
        let blankWorkout = BuildableWorkout.blank()
        templateBuffer.insert(blankWorkout)
        
        return blankWorkout
    }
    
    func deleteTemplate(withId2 id2: UUID) {

        if templateBuffer.selection?.templateWorkout?.id2 == id2 {
            templateBuffer.clearSelection()
        }

        unsortedTemplateWorkouts.removeAll { $0.id2 == id2 }
        setTemplateOrder()
    }
    
    func rememberHistoricalWorkout() -> HistoricalWorkout? {
        
        assert(templateBuffer.isReadyToEvictFinishedWorkout)
        
        guard let workout = templateBuffer.selection?.buildableWorkout,
              let historicalWorkout = HistoricalWorkout(from: workout) else {
            assertionFailure()
            return nil
        }
        
        unsortedHistoricalWorkouts.append(historicalWorkout)
        exerciseHistorian.adjust(accordingTo: historicalWorkout)
        
        if let freshTemplate = freshTemplate() {
            templateBuffer.insert(freshTemplate)
        } else {
            templateBuffer.clearSelection()
        }
        
        try? save()
        
        return historicalWorkout
    }
    
    func forgetFinishedWorkout() {
        
        assert(templateBuffer.isReadyToEvictFinishedWorkout)
        
        if let freshTemplate = freshTemplate() {
            templateBuffer.insert(freshTemplate)
        } else {
            templateBuffer.clearSelection()
        }
        
        try? save()
    }
    
    func freshTemplate() -> TemplateWorkout? {
        
        return unsortedTemplateWorkouts.first(where: { $0.id2 == lastUsedId2 }) ?? sortedTemplates.first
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
    
    func getTemplateWorkoutsHash() -> TemplateWorkoutsHash {
        
        let dtos = sortedTemplates.map { $0.getDTO() }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try? encoder.encode(dtos)
        let digest = Data(SHA256.hash(data: data ?? Data()))
        let hash = TemplateWorkoutsHash(digest: digest)
        
        return hash
    }
    
    func getHistoricalWorkoutsHash() -> HistoricalWorkoutsHash {
        
        let id2s = unsortedHistoricalWorkouts.map { $0.id2.uuidString }.sorted()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try? encoder.encode(id2s)
        let digest = Data(SHA256.hash(data: data ?? Data()))
        let hash = HistoricalWorkoutsHash(digest: digest)
        
        return hash
    }
    
    func add(_ workout: TemplateWorkout) {
        
        workout.order = unsortedTemplateWorkouts.count

        unsortedTemplateWorkouts.append(workout)

        if templateBuffer.selection == nil {
            templateBuffer.insert(workout)
        }
        
        try? save()
    }
}

// MARK: Invoked by Companion

@MainActor
extension WorkoutManager {
    
    func addWorkout(_ workout: TemplateWorkout) {
        
        workout.order = unsortedTemplateWorkouts.count

        unsortedTemplateWorkouts.append(workout)

        if templateBuffer.selection == nil {
            templateBuffer.insert(workout)
        }
        
        try? save()
    }
    
    func editTemplate(accordingTo workout: TemplateWorkout) {
        
        guard let index = unsortedTemplateWorkouts.firstIndex(where: {
            $0.id2 == workout.id2
        }) else {
            return
        }
        
        let actualWorkout: TemplateWorkout = unsortedTemplateWorkouts[index]
        
        actualWorkout.name = workout.name
        actualWorkout.unsortedExercises = workout.unsortedExercises
        
        try? save()
    }
    
    func deleteTemplate(_ workout: TemplateWorkout) {
        
        let id2 = workout.id2
        
        unsortedTemplateWorkouts.removeAll { $0.id2 == id2 }
        setTemplateOrder()

        if templateBuffer.selection?.templateWorkout?.id2 == id2 {
            if let freshTemplate = freshTemplate() {
                templateBuffer.insert(freshTemplate)
            } else {
                templateBuffer.clearSelection()
            }
        }
        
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
        
        
        if let selection = templateBuffer.selection,
           selection.state == .unstarted
        {
            templateBuffer.clearSelection()
        }
        
        unsortedTemplateWorkouts.removeAll()
        unsortedTemplateWorkouts.append(contentsOf: templates)
        
        if let freshTemplate = freshTemplate() {
            
            if let selection = templateBuffer.selection {
                
                if selection.state == .unstarted {
                    
                    templateBuffer.insert(freshTemplate)
                }
            } else {
                
                templateBuffer.insert(freshTemplate)
            }
        }
        
        try? save()
    }
}
