//
//  BuildableWorkout+WatchTransferrable.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

extension BuildableWorkout: WatchTransferrable {
    
    func dictionaryForm() throws -> [String: Any] {
        return try getDTO().dictionaryForm()
    }
    
    convenience init(fromDictionary dictionary: [String: Any]) throws {
        
        let dto = try DTO(fromDictionary: dictionary)
        self.init(fromDTO: dto)
    }
}

public extension BuildableWorkout {
    
    nonisolated
    struct DTO: Codable & WatchTransferrable & Equatable {
        
        public var id2: UUID
        
        public var parentId2: UUID?
        
        public var name: String
        
        public var state: State
        
        public var startInstant: Date?
        
        public var plannedExercises: [Exercise.DTO]
        
        public var unplannedExercises: [Exercise.DTO]
    }
    
    func getDTO() -> DTO {
        
        return DTO(
            id2: id2,
            parentId2: parentId2,
            name: name,
            state: state,
            startInstant: startInstant,
            plannedExercises: plannedExercises.sortedByOrder.map { $0.getDTO() },
            unplannedExercises: unplannedExercises.sortedByOrder.map { $0.getDTO() }
        )
    }
    
    convenience init(fromDTO dto: DTO) {
        
        self.init(
            id2: dto.id2,
            parentId2: dto.parentId2,
            name: dto.name,
            state: dto.state,
            startInstant: dto.startInstant,
            plannedExercises: dto.plannedExercises.map { Exercise(fromDTO: $0) },
            unplannedExercises: dto.unplannedExercises.map { Exercise(fromDTO: $0) }
        )
    }
}
