//
//  TemplateBuffer+Selection.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

public extension TemplateBuffer {
    
    enum Selection {
        
        case template(TemplateWorkout)
        
        case buildable(BuildableWorkout)
        
        public var templateWorkout: TemplateWorkout? {
            
            guard case .template(let template) = self else { return nil }
            return template
        }
        
        public var buildableWorkout: BuildableWorkout? {
            
            guard case .buildable(let workout) = self else { return nil }
            return workout
        }
        
        public var templateId2: UUID? {
            
            switch self {
            case .template(let template): return template.id2
            case .buildable(let workout): return workout.parentId2
            }
        }
        
        public var name: String {
            
            switch self {
            case .template(let template): return template.name
            case .buildable(let workout): return workout.name
            }
        }
        
        public var state: BuildableWorkout.State {
            
            switch self {
            case .template: return .unstarted
            case .buildable(let workout): return workout.state
            }
        }
        
        public var sortedExercises: [Exercise] {
            
            switch self {
            case .template(let template): return template.sortedExercises
            case .buildable(let workout): return workout.sortedExercises
            }
        }
    }
}
