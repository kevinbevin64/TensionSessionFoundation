//
//  ApprovalStatus+TemplateWorkout.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 11/3/26.
//

import Foundation

extension ApprovalStatus {

    enum TemplateWorkout: Codable & WatchTransferrable {

        case approved(TensionSessionFoundation.TemplateWorkout.DTO)

        case denied(TensionSessionFoundation.TemplateWorkout.DTO)

        case nonexistent(id2: UUID)
    }
}
