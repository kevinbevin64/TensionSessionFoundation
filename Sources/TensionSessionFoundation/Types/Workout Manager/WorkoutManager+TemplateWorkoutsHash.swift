//
//  WorkoutManager+TemplateWorkoutsHash.swift
//  TensionSession
//
//  Created by Kevin Chen on 9/16/26.
//

import CryptoKit
import Foundation

public extension WorkoutManager {
    
    struct TemplateWorkoutsHash: Codable, Equatable, WatchTransferrable {
        
        public var digest: Data
        
        public init(digest: Data) {
            self.digest = digest
        }
        
        public var hexString: String {
            digest.map { String(format: "%02x", $0) }.joined()
        }
    }
}

@MainActor
public extension WorkoutManager {
    
    func getTemplateWorkoutsHash() -> TemplateWorkoutsHash {
        
        let dtos = sortedTemplates.map { $0.getDTO() }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try? encoder.encode(dtos)
        let digest = Data(SHA256.hash(data: data ?? Data()))
        let hash = TemplateWorkoutsHash(digest: digest)
        
        return hash
    }
}
