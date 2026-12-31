//
//  Weight.swift
//  TensionSession
//
//  Created by Kevin Chen on 8/26/26.
//

nonisolated
public enum Weights {
    
    public static let range = 0.0...999.0
    
    public static let valueOptions = Array(stride(
        from: range.lowerBound,
        through: range.upperBound,
        by: 0.5
    ))
}
