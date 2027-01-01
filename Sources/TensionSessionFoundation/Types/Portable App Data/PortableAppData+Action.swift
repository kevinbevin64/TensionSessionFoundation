//
//  PortableAppData+Action.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
public extension PortableAppData {
    
    nonisolated
    enum Action: Equatable {
        
        public enum Target {
            
            case template
            case history
        }
        
        case add(Target)
        case edit(Target)
        case delete(Target)
    }
}

nonisolated
extension PortableAppData.Change {
    
    var action: PortableAppData.Action {
        
        switch self {
        case .addTemplateWorkout: .add(.template)
        case .editTemplateWorkout: .edit(.template)
        case .deleteTemplateWorkout: .delete(.template)
        case .addHistoricalWorkout: .add(.history)
        case .editHistoricalWorkout: .edit(.history)
        case .deleteHistoricalWorkout: .delete(.history)
        }
    }
}
#endif // os(iOS)
