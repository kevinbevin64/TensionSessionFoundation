//
//  BuildableWorkout+Hashable.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

nonisolated extension BuildableWorkout: Hashable {
    
    public static func == (lhs: BuildableWorkout, rhs: BuildableWorkout) -> Bool {
        
        return lhs === rhs
    }
    
    public func hash(into hasher: inout Hasher) {
        
        hasher.combine(ObjectIdentifier(self))
    }
}
