//
//  PortableAppData+Validator.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import Foundation

extension PortableAppData {
    
    nonisolated
    struct Validator {
        
        struct InvalidCommand: Swift.Error {
            
            let reason: String
        }
        
        let export: Export
    }
}

nonisolated
extension PortableAppData.Validator {
    
    func getChanges(from commands: PortableAppData.Commands) throws -> [PortableAppData.Change] {
        
        var changes: [PortableAppData.Change] = []
        var changedTemplateId2s: Set<UUID> = []
        var changedHistoryId2s: Set<UUID> = []
        var reasons: [String] = []
        
        for (index, command) in commands.commands.enumerated() {
            
            do {
                let change = try getChange(from: command)
                
                let isFirstForWorkout = switch change {
                case .addTemplateWorkout, .addHistoricalWorkout:
                    true
                case .editTemplateWorkout(let workout):
                    changedTemplateId2s.insert(workout.id2).inserted
                case .deleteTemplateWorkout(let id2):
                    changedTemplateId2s.insert(id2).inserted
                case .editHistoricalWorkout(let workout):
                    changedHistoryId2s.insert(workout.id2).inserted
                case .deleteHistoricalWorkout(let id2):
                    changedHistoryId2s.insert(id2).inserted
                }
                
                try require(isFirstForWorkout, "Another command is about the same workout.")
                
                changes.append(change)
            } catch let error as InvalidCommand {
                reasons.append("Command \(index + 1): \(error.reason)")
            }
        }
        
        guard reasons.isEmpty else {
            throw PortableAppData.Error.invalidCommands(reasons)
        }
        
        return changes
    }
    
    private func getChange(from command: PortableAppData.Command) throws -> PortableAppData.Change {
        
        switch command {
            
        case .addTemplateWorkout(let workout):
            return .addTemplateWorkout(try getTemplateWorkout(from: workout, replacing: nil))
            
        case .editTemplateWorkout(let id2, let workout):
            let current = try getCurrentTemplateWorkout(withId2: id2)
            return .editTemplateWorkout(try getTemplateWorkout(from: workout, replacing: current))
            
        case .deleteTemplateWorkout(let id2):
            return .deleteTemplateWorkout(id2: try getCurrentTemplateWorkout(withId2: id2).id2)
            
        case .addHistoricalWorkout(let workout):
            return .addHistoricalWorkout(try getHistoricalWorkout(from: workout, replacing: nil))
            
        case .editHistoricalWorkout(let id2, let workout):
            let current = try getCurrentHistoricalWorkout(withId2: id2)
            return .editHistoricalWorkout(try getHistoricalWorkout(from: workout, replacing: current))
            
        case .deleteHistoricalWorkout(let id2):
            return .deleteHistoricalWorkout(id2: try getCurrentHistoricalWorkout(withId2: id2).id2)
        }
    }
    
    private func require(_ condition: Bool, _ reason: String) throws {
        
        if condition == false {
            throw InvalidCommand(reason: reason)
        }
    }
}

// MARK: Workouts

nonisolated
private extension PortableAppData.Validator {
    
    func getCurrentTemplateWorkout(
        withId2 text: String
    ) throws -> PortableAppData.Export.TemplateWorkout {
        let id2 = try getId2(from: text)
        
        guard let workout = export.templateWorkouts.first(where: { $0.id2 == id2 }) else {
            throw InvalidCommand(reason: "There is no plan with the id2 \(text).")
        }
        
        return workout
    }
    
    func getCurrentHistoricalWorkout(
        withId2 text: String
    ) throws -> PortableAppData.Export.HistoricalWorkout {
        let id2 = try getId2(from: text)
        
        guard let workout = export.historicalWorkouts.first(where: { $0.id2 == id2 }) else {
            throw InvalidCommand(reason: "There is no past workout with the id2 \(text).")
        }
        
        return workout
    }
    
    func getTemplateWorkout(
        from workout: PortableAppData.Import.TemplateWorkout,
        replacing current: PortableAppData.Export.TemplateWorkout?
    ) throws -> PortableAppData.Export.TemplateWorkout {
        let name = workout.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let minNameLength = WorkoutNames.minTemplateNameLength
        try require(name.count >= minNameLength, "The name \"\(name)\" has fewer than \(minNameLength) characters.")
        
        let kinds = workout.exercises.map { $0.kind }
        try require(Set(kinds).count == kinds.count, "\"\(name)\" has the same exercise twice.")
        
        for exercise in workout.exercises {
            try require(
                Weights.valueOptions.contains(exercise.weightPlanned.value),
                "\(exercise.kind) has a planned weight that isn't from \(Weights.range) in steps of 0.5."
            )
        }
        
        let exercises = try workout.exercises.map { exercise in
            try getExercise(
                kind: exercise.kind,
                equipment: exercise.equipment,
                setsPlanned: exercise.setsPlanned,
                repsPlanned: exercise.repsPlanned,
                weightPlanned: exercise.weightPlanned,
                setDetails: []
            )
        }
        
        return PortableAppData.Export.TemplateWorkout(
            id2: current?.id2 ?? UUID(),
            order: current?.order ?? export.templateWorkouts.count,
            name: name,
            sortedExercises: numbered(exercises, reusingId2sFrom: current?.sortedExercises ?? [])
        )
    }
    
    func getHistoricalWorkout(
        from workout: PortableAppData.Import.HistoricalWorkout,
        replacing current: PortableAppData.Export.HistoricalWorkout?
    ) throws -> PortableAppData.Export.HistoricalWorkout {
        let name = workout.name.trimmingCharacters(in: .whitespacesAndNewlines)
        try require(name.isEmpty == false, "A past workout has no name.")
        
        let startInstant = try getDate(from: workout.startInstant)
        try require(startInstant <= .now, "\"\(name)\" starts in the future.")
        
        return PortableAppData.Export.HistoricalWorkout(
            id2: current?.id2 ?? UUID(),
            name: name,
            startInstant: startInstant,
            plannedExercises: numbered(
                try workout.plannedExercises.map { try getExercise(from: $0) },
                reusingId2sFrom: current?.plannedExercises ?? []
            ),
            unplannedExercises: numbered(
                try workout.unplannedExercises.map { try getExercise(from: $0) },
                reusingId2sFrom: current?.unplannedExercises ?? []
            )
        )
    }
}

// MARK: Exercises

nonisolated
private extension PortableAppData.Validator {
    
    func getExercise(
        from exercise: PortableAppData.Import.HistoricalExercise
    ) throws -> Exercise.DTO {
        let setDetails = try exercise.setDetails.map { completedSet in
            try require(
                Reps.range.contains(completedSet.repsDone),
                "\(exercise.kind) has a set with \(completedSet.repsDone) reps, which isn't from \(Reps.range)."
            )
            
            return SetDetail(
                repsDone: completedSet.repsDone,
                weightUsed: try getWeight(from: completedSet.weightUsed)
            )
        }
        
        return try getExercise(
            kind: exercise.kind,
            equipment: exercise.equipment,
            setsPlanned: exercise.setsPlanned,
            repsPlanned: exercise.repsPlanned,
            weightPlanned: exercise.weightPlanned,
            setDetails: setDetails
        )
    }
    
    func getExercise(
        kind kindName: String,
        equipment equipmentName: String,
        setsPlanned: Int,
        repsPlanned: Int,
        weightPlanned: PortableAppData.Import.Weight,
        setDetails: [SetDetail]
    ) throws -> Exercise.DTO {
        guard let kind = export.exerciseCatalog.first(where: { $0.name == kindName }) else {
            throw InvalidCommand(reason: "\"\(kindName)\" isn't in exerciseCatalog.")
        }
        
        guard let equipment = Exercise.Equipment(rawValue: equipmentName) else {
            throw PortableAppData.Error.importFailed("\"\(equipmentName)\" isn't a kind of equipment.")
        }
        
        try require(Sets.range.contains(setsPlanned), "\(kindName) has \(setsPlanned) planned sets, which isn't from \(Sets.range).")
        try require(Reps.range.contains(repsPlanned), "\(kindName) has \(repsPlanned) planned reps, which isn't from \(Reps.range).")
        
        return Exercise.DTO(
            id2: UUID(),
            order: 0,
            kind: kind,
            equipment: equipment,
            setsPlanned: setsPlanned,
            repsPlanned: repsPlanned,
            weightPlanned: try getWeight(from: weightPlanned),
            setDetails: setDetails
        )
    }
    
    // An exercise that stays in a workout keeps its id2, so a workout in progress can still find it in its plan
    func numbered(
        _ exercises: [Exercise.DTO],
        reusingId2sFrom currentExercises: [Exercise.DTO]
    ) -> [Exercise.DTO] {
        var unusedExercises = currentExercises
        
        return exercises.enumerated().map { index, exercise in
            
            var exercise = exercise
            exercise.order = index
            
            if let match = unusedExercises.firstIndex(where: { $0.kind.name == exercise.kind.name }) {
                exercise.id2 = unusedExercises.remove(at: match).id2
            }
            
            return exercise
        }
    }
}

// MARK: Values

nonisolated
private extension PortableAppData.Validator {
    
    func getId2(from text: String) throws -> UUID {
        
        guard let id2 = UUID(uuidString: text) else {
            throw PortableAppData.Error.importFailed("\"\(text)\" isn't an id2.")
        }
        
        return id2
    }
    
    func getDate(from text: String) throws -> Date {
        
        guard let date = try? Date(text, strategy: .iso8601) else {
            throw PortableAppData.Error.importFailed("\"\(text)\" isn't a date like 2026-12-31T09:00:00Z.")
        }
        
        return date
    }
    
    func getWeight(from weight: PortableAppData.Import.Weight) throws -> Weight {
        
        guard let unit = Weight.Unit(rawValue: weight.unit) else {
            throw PortableAppData.Error.importFailed("\"\(weight.unit)\" isn't a unit of weight.")
        }
        
        try require(Weights.range.contains(weight.value), "A weight of \(weight.value) isn't from \(Weights.range).")
        
        return Weight(weight.value, unit)
    }
}
#endif // os(iOS)
