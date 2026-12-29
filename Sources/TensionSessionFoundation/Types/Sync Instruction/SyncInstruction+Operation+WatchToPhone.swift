//
//  SyncInstruction+Operation+WatchToPhone.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 10/22/26.
//

extension SyncInstruction.Operation {
    
    enum WatchToPhone: Codable {
        
        case addHistoricalWorkout(workout: HistoricalWorkout.DTO)
        case historicalWorkoutsHashCheckRequest(hash: WorkoutManager.HistoricalWorkoutsHash)
        case historicalWorkoutsHashCheckReply(status: SyncStatus.HistoricalWorkouts)
        case templateWorkoutsHashCheckRequest(hash: WorkoutManager.TemplateWorkoutsHash)
        case exerciseCatalogHashCheckRequest(hash: Exercise.Catalog.DTO.Hash)
        case requestTemplateWorkoutEditApproval(former: TemplateWorkout.DTO, final: TemplateWorkout.DTO)

        // User Info

        case requestUserInfoEditApproval(former: UserInfo.DTO, final: UserInfo.DTO)
        case requestUserInfoOverwrite
    }
}
