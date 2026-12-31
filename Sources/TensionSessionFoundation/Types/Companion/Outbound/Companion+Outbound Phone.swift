//
//  Companion+Outbound Phone.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 11/2/26.
//

#if os(iOS)
public extension Companion {
    
    func addTemplateWorkout(_ workout: TemplateWorkout) {
        
        send(.addTemplateWorkout(workout: workout.getDTO()))
    }
    
    func editTemplateWorkout(_ workout: TemplateWorkout) {
        
        send(.editTemplateWorkout(workout: workout.getDTO()))
    }
    
    func deleteTemplateWorkout(_ workout: TemplateWorkout) {
        
        send(.deleteTemplateWorkout(id2: workout.id2))
    }
    
    func editHistoricalWorkout(_ workout: HistoricalWorkout) {
        
        send(.editHistoricalWorkout(workout: workout.getDTO()))
    }
    
    func deleteHistoricalWorkout(_ workout: HistoricalWorkout) {
        
        send(.deleteHistoricalWorkout(id2: workout.id2))
    }
    
    func editExerciseCatalog(_ catalog: Exercise.Catalog) {
        
        send(.editExerciseCatalog(catalog: catalog.getDTO()))
    }

    func editUserInfo(_ userInfo: UserInfo) {

        send(.editUserInfo(userInfo: userInfo.getDTO()))
    }
}
#endif // os(iOS)
