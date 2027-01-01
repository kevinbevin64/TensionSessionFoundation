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
        
        try getString(
            instructions: PortableAppData.instructions,
            dataTitle: "Data"
        )
    }
}

nonisolated
public extension PortableAppData.Preview {
    
    func getString() throws -> String {
        
        try export.getString(
            instructions: PortableAppData.previewInstructions(commandCount: changes.count),
            dataTitle: "Data if the commands are applied"
        )
    }
}

nonisolated
private extension PortableAppData.Export {
    
    func getString(instructions: String, dataTitle: String) throws -> String {
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        
        let commandFormat = try encoder.encode(PortableAppData.Commands.generationSchema)
        let data = try encoder.encode(self)
        
        return """
            # Instructions
            
            \(instructions)
            
            # Command format
            
            \(String(decoding: commandFormat, as: UTF8.self))
            
            # \(dataTitle)
            
            \(String(decoding: data, as: UTF8.self))
            """
    }
}
#endif // os(iOS)
