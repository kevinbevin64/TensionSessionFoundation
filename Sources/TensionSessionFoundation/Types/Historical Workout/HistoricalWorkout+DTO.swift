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
        
        // Not called `sortedExercises`, so a workout sent before the update but received after it
        // fails to decode. It still has its old id2 and would be added as a duplicate.
        public var exercises: [Exercise.DTO]
    }
    
    func getDTO() -> DTO {
        
        return DTO(
            id2: id2,
            name: name,
            startInstant: startInstant,
            exercises: sortedExercises.map { $0.getDTO() }
        )
    }
    
    convenience init(fromDTO dto: DTO) {
        
        self.init(
            id2: dto.id2,
            name: dto.name,
            startInstant: dto.startInstant,
            exercises: dto.exercises.map { Exercise(fromDTO: $0) }
        )
    }
}
