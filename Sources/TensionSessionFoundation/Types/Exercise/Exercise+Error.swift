//
//  Exercise+Error.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

public extension Exercise {
    
    enum Error: Swift.Error {
        
        case kindDoesNotExist
        
        case kindAlreadyUtilized
    }
}
