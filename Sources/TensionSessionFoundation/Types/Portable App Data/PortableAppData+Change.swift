//
//  PortableAppData+Change.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import Foundation

extension PortableAppData {
    
    nonisolated
    enum Change: Equatable {
        
        case addTemplateWorkout(Export.TemplateWorkout)
        
        case editTemplateWorkout(Export.TemplateWorkout)
        
        case deleteTemplateWorkout(id2: UUID)
        
        case addHistoricalWorkout(Export.HistoricalWorkout)
        
        case editHistoricalWorkout(Export.HistoricalWorkout)
        
        case deleteHistoricalWorkout(id2: UUID)
    }
}
#endif // os(iOS)
