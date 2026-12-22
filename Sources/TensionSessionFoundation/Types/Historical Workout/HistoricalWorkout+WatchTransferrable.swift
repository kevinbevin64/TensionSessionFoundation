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
