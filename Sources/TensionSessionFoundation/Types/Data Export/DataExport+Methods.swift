//
//  DataExport+Methods.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/30/26.
//

import Foundation

nonisolated
public extension DataExport {
    
    func getDictionary() throws -> [String: Any] {
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        
        let data = try encoder.encode(self)
        let object = try JSONSerialization.jsonObject(with: data)
        
        guard let dictionary = object as? [String: Any] else {
            throw Error.notDictionary
        }
        
        return dictionary
    }
    
    func getString() throws -> String {
        
        let data = try JSONSerialization.data(
            withJSONObject: getDictionary(),
            options: [.sortedKeys]
        )
        
        return String(decoding: data, as: UTF8.self)
    }
}
