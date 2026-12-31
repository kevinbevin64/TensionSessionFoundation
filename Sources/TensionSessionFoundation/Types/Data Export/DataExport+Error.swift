//
//  DataExport+Error.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/30/26.
//

import Foundation

public extension DataExport {
    
    nonisolated
    enum Error: LocalizedError {
        
        case notDictionary
        
        public var errorDescription: String? {
            
            switch self {
            case .notDictionary:
                "The exported data couldn't be converted into a dictionary."
            }
        }
    }
}
