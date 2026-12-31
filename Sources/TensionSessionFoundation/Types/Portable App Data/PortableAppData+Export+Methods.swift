//
//  PortableAppData+Export+Methods.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import Foundation

nonisolated
public extension PortableAppData.Export {
    
    func getString() throws -> String {
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        
        let commandFormat = try encoder.encode(PortableAppData.Commands.generationSchema)
        let data = try encoder.encode(self)
        
        return """
            # Instructions
            
            \(PortableAppData.instructions)
            
            # Command format
            
            \(String(decoding: commandFormat, as: UTF8.self))
            
            # Data
            
            \(String(decoding: data, as: UTF8.self))
            """
    }
}
#endif // os(iOS)
