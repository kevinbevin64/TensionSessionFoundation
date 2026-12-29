//
//  WorkoutManager+HistoricalWorkoutsHash.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 11/4/26.
//

import CryptoKit
import Foundation

public extension WorkoutManager {
    
    struct HistoricalWorkoutsHash: Codable, Equatable, WatchTransferrable {
        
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
    
    func getHistoricalWorkoutsHash() -> HistoricalWorkoutsHash {
        
        let id2s = unsortedHistoricalWorkouts.map { $0.id2.uuidString }.sorted()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try? encoder.encode(id2s)
        let digest = Data(SHA256.hash(data: data ?? Data()))
        let hash = HistoricalWorkoutsHash(digest: digest)
        
        return hash
    }
}
