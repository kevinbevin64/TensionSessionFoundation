//
//  BuildNumber.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import Foundation

nonisolated enum BuildNumber {
    
    static func get() -> Int {
        
        guard let text = Bundle.main.infoDictionary?["CFBundleVersion"] as? String,
              let buildNumber = Int(text) else {
            assertionFailure()
            return 0
        }
        
        return buildNumber
    }
}
