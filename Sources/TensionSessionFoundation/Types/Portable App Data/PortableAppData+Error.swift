//
//  PortableAppData+Error.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import Foundation

public extension PortableAppData {
    
    nonisolated
    enum Error: LocalizedError, Equatable {
        
        case importFailed(String)
        
        case invalidCommands([String])
        
        public var errorDescription: String? {
            
            switch self {
            case .importFailed(let reason):
                "The commands couldn't be read. \(reason)"
            case .invalidCommands(let reasons):
                "The commands can't be applied. \(reasons.joined(separator: " "))"
            }
        }
    }
}
#endif // os(iOS)
