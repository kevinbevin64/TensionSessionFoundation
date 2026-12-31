//
//  PortableAppData+Instructions.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
extension PortableAppData {
    
    nonisolated
    static let instructions = """
        This is data from Tension Session, a gym app. \
        Use it to answer my questions about my workouts. \
        When I ask for changes, write commands that I can paste back into the app.
        
        ## What the data means
        
        - `templateWorkouts` are my plans: workouts I can start.
        - `historicalWorkouts` are workouts I have already done.
        - `exerciseCatalog` lists every exercise that the app knows.
        - `setsPlanned`, `repsPlanned`, and `weightPlanned` are the goal for an exercise.
        - `setDetails` are the sets I actually completed. It is always empty in a plan.
        - `unplannedExercises` are exercises I added during a workout.
        - `id2` identifies a workout.
        
        ## How to write commands
        
        - Reply with only one JSON object that follows the command format below.
        - An edit replaces the whole workout. Include everything that should stay, not just what changes.
        - Copy the `id2` of the workout to edit or delete from the data.
        - Exercises go in the order they should appear.
        - Two commands can't be about the same workout.
        - Only use exercises from `exerciseCatalog`, with the exact same name.
        - A plan's name needs at least \(WorkoutNames.minTemplateNameLength) characters.
        - A plan can't have the same exercise twice.
        - Weights in a plan go up in steps of 0.5.
        - A workout I have already done can't start in the future.
        - If any command is invalid, none of them are applied.
        
        After reading the commands, the app can give me what my data would look like with them applied. \
        If I paste that back to you, check that it has the changes I asked for and that nothing else changed.
        """
}
#endif // os(iOS)
