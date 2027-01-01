//
//  WorkoutManager+PortableAppData.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import Foundation

@MainActor
public extension WorkoutManager {
    
    func apply(_ preview: PortableAppData.Preview, companion: Companion) throws {
        
        // Check everything first, so that either all of the changes are made or none are
        for change in preview.changes {
            try checkIsStillPossible(change)
        }
        
        for change in preview.changes {
            apply(change, companion: companion)
        }
    }
}

@MainActor
private extension WorkoutManager {
    
    func checkIsStillPossible(_ change: PortableAppData.Change) throws {
        
        let workoutStillExists = switch change {
        case .addTemplateWorkout, .addHistoricalWorkout:
            true
        case .editTemplateWorkout(let workout):
            unsortedTemplateWorkouts.contains { $0.id2 == workout.id2 }
        case .deleteTemplateWorkout(let id2):
            unsortedTemplateWorkouts.contains { $0.id2 == id2 }
        case .editHistoricalWorkout(let workout):
            unsortedHistoricalWorkouts.contains { $0.id2 == workout.id2 }
        case .deleteHistoricalWorkout(let id2):
            unsortedHistoricalWorkouts.contains { $0.id2 == id2 }
        }
        
        guard workoutStillExists else {
            throw PortableAppData.Error.invalidCommands([
                "A workout to edit or delete no longer exists."
            ])
        }
    }
    
    func apply(_ change: PortableAppData.Change, companion: Companion) {
        
        switch change {
            
        case .addTemplateWorkout(let dto):
            let workout = TemplateWorkout(fromDTO: dto)
            addWorkout(workout)
            companion.addTemplateWorkout(workout)
            
        case .editTemplateWorkout(let dto):
            guard let workout = unsortedTemplateWorkouts.first(where: { $0.id2 == dto.id2 }) else { return }
            var dto = dto
            dto.order = workout.order
            editTemplate(accordingTo: TemplateWorkout(fromDTO: dto))
            companion.editTemplateWorkout(workout)
            
        case .deleteTemplateWorkout(let id2):
            guard let workout = unsortedTemplateWorkouts.first(where: { $0.id2 == id2 }) else { return }
            companion.deleteTemplateWorkout(workout)
            deleteTemplate(workout)
            
        case .addHistoricalWorkout(let dto):
            let workout = HistoricalWorkout(fromDTO: dto)
            addHistoricalWorkout(workout)
            companion.addHistoricalWorkout(workout)
            
        case .editHistoricalWorkout(let dto):
            guard let workout = unsortedHistoricalWorkouts.first(where: { $0.id2 == dto.id2 }) else { return }
            editHistoricalWorkout(accordingTo: dto)
            companion.editHistoricalWorkout(workout)
            
        case .deleteHistoricalWorkout(let id2):
            guard let workout = unsortedHistoricalWorkouts.first(where: { $0.id2 == id2 }) else { return }
            companion.deleteHistoricalWorkout(workout)
            deleteHistoricalWorkout(withId2: id2)
        }
    }
}
#endif // os(iOS)
