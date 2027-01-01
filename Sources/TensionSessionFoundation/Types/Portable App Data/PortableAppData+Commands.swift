//
//  PortableAppData+Commands.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import Foundation
import FoundationModels

extension PortableAppData {
    
    @Generable(description: "A batch of changes to workouts.")
    nonisolated
    public struct Commands {
        
        let commands: [Command]
    }
}

extension PortableAppData {
    
    @Generable(description: "One change to one workout.")
    nonisolated
    enum Command {
        
        case addTemplateWorkout(workout: Import.TemplateWorkout)
        
        case editTemplateWorkout(id2: String, workout: Import.TemplateWorkout)
        
        case deleteTemplateWorkout(id2: String)
        
        case addHistoricalWorkout(workout: Import.HistoricalWorkout)
        
        case editHistoricalWorkout(id2: String, workout: Import.HistoricalWorkout)
        
        case deleteHistoricalWorkout(id2: String)
    }
}

nonisolated
public extension PortableAppData.Commands {
    
    init(from text: String) throws {
        
        // Leaves out anything the AI wrote around the JSON
        guard let start = text.firstIndex(of: "{"),
              let end = text.lastIndex(of: "}"),
              start < end else {
            throw PortableAppData.Error.importFailed("There is no JSON in the text.")
        }
        
        let json = String(text[start...end])
        
        do {
            // GeneratedContent may accept JSON that is cut off, so check that it's complete first
            _ = try JSONSerialization.jsonObject(with: Data(json.utf8))
            try self.init(GeneratedContent(json: json))
        } catch {
            throw PortableAppData.Error.importFailed("The JSON doesn't match the command format.")
        }
    }
}
#endif // os(iOS)
