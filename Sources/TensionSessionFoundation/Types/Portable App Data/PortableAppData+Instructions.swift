//
//  PortableAppData+Instructions.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
nonisolated
extension PortableAppData {
    
    static let instructions = """
        This is data from Tension Session, a gym app. \
        Use it to answer my questions about my workouts. \
        When I ask for changes, write commands that I can paste back into the app.
        
        \(dataInstructions)
        
        \(commandInstructions)
        
        After reading the commands, the app can give me what my data would look like with them applied. \
        If I paste that back to you, check that it has the changes I asked for and that nothing else changed.
        """
    
    static func previewInstructions(commandCount: Int) -> String {
        
        """
        This is from Tension Session, a gym app. \
        I pasted commands into the app, and they are waiting for my approval. \
        Number of commands waiting: \(commandCount).
        
        The data below is not what is in the app right now. \
        It is what my data would be if I approve the commands and they are applied. \
        Nothing has changed yet, and applying the commands can't be undone.
        
        ## What to do
        
        - Check that the data has the changes I asked for and that nothing else changed.
        - If you don't know what I asked for or what my data was before, ask me.
        - If everything is right, tell me that I can approve the commands.
        - If something is wrong, tell me what it is, then write a full new set of commands. \
        They replace the ones that are waiting.
        - New commands apply to the data in the app right now, not to the data below. \
        A workout that the waiting commands add can't be edited or deleted, because it isn't in the app yet. Add it again instead.
        
        \(dataInstructions)
        
        \(commandInstructions)
        """
    }
    
    private static let dataInstructions = """
        ## What the data means
        
        - `templateWorkouts` are my plans: workouts I can start.
        - `historicalWorkouts` are workouts I have already done.
        - `exerciseCatalog` lists every exercise that the app knows.
        - `setsPlanned`, `repsPlanned`, and `weightPlanned` are the goal for an exercise.
        - `setDetails` are the sets I actually completed. It is always empty in a plan.
        - `unplannedExercises` are exercises I added during a workout.
        - `id2` identifies a workout.
        """
    
    private static let commandInstructions = """
        ## How to write commands
        
        - Write all the commands as one JSON object that follows the command format below.
        - Put that JSON object in one code block, with nothing else in the block, so it's easy for me to copy.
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
        """
}
#endif // os(iOS)
