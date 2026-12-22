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
    
    var selectedTemplate: TemplateWorkout? {
        
        return unsortedTemplateWorkouts.first(where: { $0.id2 == templateSelection.id2 }) ?? sortedTemplates.first
    }
    
    func selectTemplate(_ template: TemplateWorkout) {
        
        assert(templateBuffer.canSelectionBeBlindlyOverwritten)
        
        templateBuffer.clearSelection()
        templateSelection.id2 = template.id2
    }
    
    func startWorkout(from template: TemplateWorkout) {
        
        selectTemplate(template)
        templateBuffer.insert(BuildableWorkout(from: template))
        templateBuffer.start()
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
    
    @discardableResult
    func useBlankTemplate() -> BuildableWorkout {
        
        let blankWorkout = BuildableWorkout.blank()
        templateBuffer.insert(blankWorkout)
        
        return blankWorkout
    }
    
    func deleteTemplate(withId2 id2: UUID) {

        unsortedTemplateWorkouts.removeAll { $0.id2 == id2 }
        setTemplateOrder()
    }
    
    func rememberHistoricalWorkout() -> HistoricalWorkout? {
        
        assert(templateBuffer.isReadyToEvictFinishedWorkout)
        
        guard let workout = templateBuffer.selection,
              let historicalWorkout = workout.convertToHistoricalWorkout() else {
            assertionFailure()
            return nil
        }
        
        unsortedHistoricalWorkouts.append(historicalWorkout)
        exerciseHistorian.adjust(accordingTo: historicalWorkout)
        
        templateBuffer.clearSelection()
        
        try? save()
        
        return historicalWorkout
    }
    
    func forgetFinishedWorkout() {
        
        assert(templateBuffer.isReadyToEvictFinishedWorkout)
        
        templateBuffer.clearSelection()
        
        try? save()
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

        try? save()
    }
}

// MARK: Invoked by Companion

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
