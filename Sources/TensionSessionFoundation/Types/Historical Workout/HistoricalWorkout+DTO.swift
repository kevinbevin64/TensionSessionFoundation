//
//  HistoricalWorkout+DTO.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

public extension HistoricalWorkout {
    
    nonisolated
    struct DTO: Codable & WatchTransferrable & Equatable {
        
        public var id2: UUID
        
        public var name: String
        
        public var startInstant: Date
        
        public var plannedExercises: [Exercise.DTO]
        
        public var unplannedExercises: [Exercise.DTO]
    }
    
    func getDTO() -> DTO {
        
        return DTO(
            id2: id2,
            name: name,
            startInstant: startInstant,
            plannedExercises: sortedPlannedExercises.map { $0.getDTO() },
            unplannedExercises: sortedUnplannedExercises.map { $0.getDTO() }
        )
    }
    
    convenience init(fromDTO dto: DTO) {
        
        self.init(
            id2: dto.id2,
            name: dto.name,
            startInstant: dto.startInstant,
            plannedExercises: dto.plannedExercises.map { Exercise(fromDTO: $0) },
            unplannedExercises: dto.unplannedExercises.map { Exercise(fromDTO: $0) }
        )
    }
}
