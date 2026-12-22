//
//  HistoricalWorkout+WatchTransferrable.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

extension HistoricalWorkout: WatchTransferrable {
    
    func dictionaryForm() throws -> [String: Any] {
        return try getDTO().dictionaryForm()
    }
    
    convenience init(fromDictionary dictionary: [String: Any]) throws {
        
        let dto = try DTO(fromDictionary: dictionary)
        self.init(fromDTO: dto)
    }
}

public extension HistoricalWorkout {
    
    nonisolated
    struct DTO: Codable & WatchTransferrable & Equatable {
        
        public var id2: UUID
        
        public var name: String
        
        public var startInstant: Date
        
        // Not called `sortedExercises`, so history from a device that hasn't updated yet fails to
        // decode. Its workouts still have their old id2s and would be added as duplicates.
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
