//
//  PortableAppData+Preview.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
public extension PortableAppData {
    
    nonisolated
    struct Preview: Equatable {
        
        public let export: Export
        
        let changes: [Change]
        
        public var actions: [Action] { changes.map { $0.action } }
    }
}

nonisolated
public extension PortableAppData.Export {
    
    func preview(_ commands: PortableAppData.Commands) throws -> PortableAppData.Preview {
        
        let changes = try PortableAppData.Validator(export: self).getChanges(from: commands)
        
        var result = self
        
        for change in changes {
            result.apply(change)
        }
        
        return PortableAppData.Preview(export: result, changes: changes)
    }
}

nonisolated
private extension PortableAppData.Export {
    
    mutating func apply(_ change: PortableAppData.Change) {
        
        switch change {
            
        case .addTemplateWorkout(let workout):
            templateWorkouts.append(workout)
            setTemplateOrder()
            
        case .editTemplateWorkout(let workout):
            templateWorkouts = templateWorkouts.map { $0.id2 == workout.id2 ? workout : $0 }
            setTemplateOrder()
            
        case .deleteTemplateWorkout(let id2):
            templateWorkouts.removeAll { $0.id2 == id2 }
            setTemplateOrder()
            
        case .addHistoricalWorkout(let workout):
            historicalWorkouts.append(workout)
            sortHistory()
            
        case .editHistoricalWorkout(let workout):
            historicalWorkouts = historicalWorkouts.map { $0.id2 == workout.id2 ? workout : $0 }
            sortHistory()
            
        case .deleteHistoricalWorkout(let id2):
            historicalWorkouts.removeAll { $0.id2 == id2 }
        }
    }
    
    mutating func setTemplateOrder() {
        
        for index in templateWorkouts.indices {
            templateWorkouts[index].order = index
        }
    }
    
    mutating func sortHistory() {
        
        historicalWorkouts.sort {
            if $0.startInstant != $1.startInstant {
                return $0.startInstant > $1.startInstant
            }
            return $0.id2.uuidString < $1.id2.uuidString
        }
    }
}
#endif // os(iOS)
