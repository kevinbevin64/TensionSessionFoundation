//
//  TemplateWorkout+WatchTransferrable.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

extension TemplateWorkout: WatchTransferrable {
    
    func dictionaryForm() throws -> [String: Any] {
        return try getDTO().dictionaryForm()
    }
    
    convenience init(fromDictionary dictionary: [String: Any]) throws {
        
        let dto = try DTO(fromDictionary: dictionary)
        self.init(fromDTO: dto)
    }
}

public extension TemplateWorkout {
    
    nonisolated
    struct DTO: Codable & WatchTransferrable & Equatable {
        
        public var id2: UUID
        
        public var order: Int
        
        public var name: String
        
        public var sortedExercises: [Exercise.DTO]
    }
    
    func getDTO() -> DTO {
        
        return DTO(
            id2: id2,
            order: order,
            name: name,
            sortedExercises: sortedExercises.map { $0.getDTO() }
        )
    }
    
    convenience init(fromDTO dto: DTO) {
        
        self.init(
            id2: dto.id2,
            order: dto.order,
            name: dto.name,
            exercises: dto.sortedExercises.map { Exercise(fromDTO: $0) }
        )
    }
}
