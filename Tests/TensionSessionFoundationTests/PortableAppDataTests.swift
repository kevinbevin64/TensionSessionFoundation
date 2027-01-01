//
//  PortableAppDataTests.swift
//  TensionSessionFoundationTests
//
//  Created by Kevin on 12/31/26.
//

#if os(iOS)
import Foundation
import FoundationModels
import Testing
@testable import TensionSessionFoundation

struct PortableAppDataTests {
    
    private typealias Commands = PortableAppData.Commands
    
    private typealias Import = PortableAppData.Import
    
    private let pushId2 = UUID()
    
    private let legId2 = UUID()
    
    private let benchId2 = UUID()
    
    private let pastId2 = UUID()
    
    // MARK: Copied text
    
    @Test func copiedTextHasEverySection() throws {
        
        let text = try makeExport().getString()
        
        #expect(text.contains("# Instructions"))
        #expect(text.contains("# Command format"))
        #expect(text.contains("# Data"))
        #expect(text.contains(pushId2.uuidString))
        #expect(text.contains("Bench Press"))
    }
    
    @Test func copiedResultSaysTheCommandsAreWaiting() throws {
        
        let text = try preview(.deleteTemplateWorkout(id2: legId2.uuidString)).getString()
        
        #expect(text.contains("waiting for my approval"))
        #expect(text.contains("Number of commands waiting: 1."))
        #expect(text.contains("# Data if the commands are applied"))
        #expect(text.contains("# Command format"))
        #expect(text.contains(pushId2.uuidString))
        #expect(text.contains(legId2.uuidString) == false)
    }
    
    @Test func commandFormatIncludesTheGuides() throws {
        
        let data = try JSONEncoder().encode(Commands.generationSchema)
        let format = String(decoding: data, as: UTF8.self)
        
        #expect(format.contains("editHistoricalWorkout"))
        #expect(format.contains("How many sets to aim for."))
        #expect(format.contains("kettlebell"))
        #expect(format.contains("999"))
    }
    
    // MARK: Reading commands
    
    @Test func readsCommandsWithTextAroundThem() throws {
        
        let commands = Commands(commands: [
            .editTemplateWorkout(id2: pushId2.uuidString, workout: makePlan()),
            .deleteTemplateWorkout(id2: legId2.uuidString)
        ])
        let json = commands.generatedContent.jsonString
        
        let readCommands = try Commands(from: "Here you go:\n```json\n\(json)\n```")
        
        let preview = try makeExport().preview(readCommands)
        #expect(preview.export.templateWorkouts.map { $0.id2 } == [pushId2])
    }
    
    @Test(arguments: ["", "Sure!", "{}", "{\"commands\": [{\"nope\": 1}]}", "{\"commands\": ["])
    func rejectsTextInTheWrongFormat(text: String) {
        
        #expect(performing: { try Commands(from: text) }, throws: { isImportError($0) })
    }
    
    @Test func rejectsValuesInTheWrongFormat() {
        
        #expect(
            performing: { try preview(.deleteTemplateWorkout(id2: "123")) },
            throws: { isImportError($0) }
        )
        #expect(
            performing: { try preview(.addHistoricalWorkout(workout: makePastWorkout(startInstant: "yesterday"))) },
            throws: { isImportError($0) }
        )
    }
    
    // MARK: Previewing
    
    @Test func addsAPlanAtTheEnd() throws {
        
        let export = try preview(.addTemplateWorkout(workout: makePlan(name: " Pull Day "))).export
        
        #expect(export.templateWorkouts.map { $0.name } == ["Push Day", "Leg Day", "Pull Day"])
        #expect(export.templateWorkouts.map { $0.order } == [0, 1, 2])
        #expect(export.historicalWorkouts == makeExport().historicalWorkouts)
    }
    
    @Test func editingAPlanKeepsItsPlaceAndExerciseId2s() throws {
        
        let workout = makePlan(name: "New Push Day", kinds: ["Squat", "Bench Press"])
        
        let edited = try preview(
            .editTemplateWorkout(id2: pushId2.uuidString, workout: workout)
        ).export.templateWorkouts[0]
        
        #expect(edited.id2 == pushId2)
        #expect(edited.order == 0)
        #expect(edited.name == "New Push Day")
        #expect(edited.sortedExercises.map { $0.kind.name } == ["Squat", "Bench Press"])
        #expect(edited.sortedExercises.map { $0.order } == [0, 1])
        #expect(edited.sortedExercises[1].id2 == benchId2)
    }
    
    @Test func deletingAPlanClosesTheGap() throws {
        
        let templateWorkouts = try preview(
            .deleteTemplateWorkout(id2: pushId2.uuidString)
        ).export.templateWorkouts
        
        #expect(templateWorkouts.map { $0.id2 } == [legId2])
        #expect(templateWorkouts.map { $0.order } == [0])
    }
    
    @Test func changesHistory() throws {
        
        let older = makePastWorkout(startInstant: "2020-01-01T09:00:00Z")
        
        let added = try preview(.addHistoricalWorkout(workout: older)).export.historicalWorkouts
        #expect(added.count == 2)
        #expect(added[0].id2 == pastId2)
        #expect(added[1].plannedExercises[0].setDetails.count == 1)
        
        let edited = try preview(
            .editHistoricalWorkout(id2: pastId2.uuidString, workout: older)
        ).export.historicalWorkouts
        #expect(edited.map { $0.id2 } == [pastId2])
        #expect(edited[0].startInstant == Date(timeIntervalSince1970: 1_577_869_200))
        
        let deleted = try preview(.deleteHistoricalWorkout(id2: pastId2.uuidString)).export.historicalWorkouts
        #expect(deleted.isEmpty)
    }
    
    @Test func allowsAPlannedExerciseWithNoCompletedSets() throws {
        
        _ = try preview(.addHistoricalWorkout(workout: makePastWorkout(setDetails: [])))
    }
    
    @Test func listsTheActionsInOrder() throws {
        
        let actions = try preview(
            .deleteHistoricalWorkout(id2: pastId2.uuidString),
            .editTemplateWorkout(id2: pushId2.uuidString, workout: makePlan()),
            .addTemplateWorkout(workout: makePlan())
        ).actions
        
        #expect(actions == [.delete(.history), .edit(.template), .add(.template)])
    }
    
    // MARK: Invalid commands
    
    @Test func rejectsWorkoutsThatDoNotExist() {
        
        expectInvalid(.deleteTemplateWorkout(id2: UUID().uuidString))
        expectInvalid(.editTemplateWorkout(id2: pastId2.uuidString, workout: makePlan()))
        expectInvalid(.deleteHistoricalWorkout(id2: pushId2.uuidString))
    }
    
    @Test func rejectsTwoCommandsAboutTheSameWorkout() {
        
        expectInvalid(
            .editTemplateWorkout(id2: pushId2.uuidString, workout: makePlan()),
            .deleteTemplateWorkout(id2: pushId2.uuidString)
        )
    }
    
    @Test func rejectsPlansThatBreakTheRules() {
        
        expectInvalid(.addTemplateWorkout(workout: makePlan(name: "Push  ")))
        expectInvalid(.addTemplateWorkout(workout: makePlan(kinds: ["Squat", "Squat"])))
        expectInvalid(.addTemplateWorkout(workout: makePlan(kinds: ["Made Up"])))
        expectInvalid(.addTemplateWorkout(workout: makePlan(setsPlanned: 0)))
        expectInvalid(.addTemplateWorkout(workout: makePlan(setsPlanned: 21)))
        expectInvalid(.addTemplateWorkout(workout: makePlan(repsPlanned: 100)))
        expectInvalid(.addTemplateWorkout(workout: makePlan(weight: 999.5)))
        expectInvalid(.addTemplateWorkout(workout: makePlan(weight: 60.25)))
    }
    
    @Test func rejectsPastWorkoutsThatBreakTheRules() {
        
        let noReps = Import.CompletedSet(repsDone: 0, weightUsed: Import.Weight(value: 60, unit: "kilograms"))
        
        expectInvalid(.addHistoricalWorkout(workout: makePastWorkout(startInstant: "2999-01-01T09:00:00Z")))
        expectInvalid(.addHistoricalWorkout(workout: makePastWorkout(setDetails: [noReps])))
    }
    
    @Test func reportsEveryInvalidCommand() {
        
        let commands = Commands(commands: [
            .addTemplateWorkout(workout: makePlan(name: "Push")),
            .addTemplateWorkout(workout: makePlan()),
            .deleteTemplateWorkout(id2: UUID().uuidString)
        ])
        
        #expect(performing: { try makeExport().preview(commands) }, throws: { error in
            guard case .invalidCommands(let reasons) = error as? PortableAppData.Error else { return false }
            return reasons.count == 2 && reasons[0].hasPrefix("Command 1") && reasons[1].hasPrefix("Command 3")
        })
    }
    
    // MARK: Helpers
    
    private func preview(_ commands: PortableAppData.Command...) throws -> PortableAppData.Preview {
        
        try makeExport().preview(Commands(commands: commands))
    }
    
    private func expectInvalid(
        _ commands: PortableAppData.Command...,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        #expect(
            sourceLocation: sourceLocation,
            performing: { try makeExport().preview(Commands(commands: commands)) },
            throws: { error in
                guard case .invalidCommands = error as? PortableAppData.Error else { return false }
                return true
            }
        )
    }
    
    private func isImportError(_ error: any Error) -> Bool {
        
        guard case .importFailed = error as? PortableAppData.Error else { return false }
        return true
    }
    
    private func makePlan(
        name: String = "Push Day",
        kinds: [String] = ["Bench Press"],
        setsPlanned: Int = 3,
        repsPlanned: Int = 8,
        weight: Double = 60.5
    ) -> Import.TemplateWorkout {
        Import.TemplateWorkout(
            name: name,
            exercises: kinds.map { kind in
                Import.TemplateExercise(
                    kind: kind,
                    equipment: "barbell",
                    setsPlanned: setsPlanned,
                    repsPlanned: repsPlanned,
                    weightPlanned: Import.Weight(value: weight, unit: "kilograms")
                )
            }
        )
    }
    
    private func makePastWorkout(
        startInstant: String = "2025-01-01T09:00:00Z",
        setDetails: [Import.CompletedSet] = [
            Import.CompletedSet(repsDone: 8, weightUsed: Import.Weight(value: 102.3, unit: "pounds"))
        ]
    ) -> Import.HistoricalWorkout {
        Import.HistoricalWorkout(
            name: "Push Day",
            startInstant: startInstant,
            plannedExercises: [
                Import.HistoricalExercise(
                    kind: "Bench Press",
                    equipment: "barbell",
                    setsPlanned: 3,
                    repsPlanned: 8,
                    weightPlanned: Import.Weight(value: 60, unit: "kilograms"),
                    setDetails: setDetails
                )
            ],
            unplannedExercises: []
        )
    }
    
    private func makeExport() -> PortableAppData.Export {
        
        let bench = Exercise.Catalog.Kind("Bench Press", isBuiltIn: true)
        
        let exercise = Exercise.DTO(
            id2: benchId2,
            order: 0,
            kind: bench,
            equipment: .barbell,
            setsPlanned: 3,
            repsPlanned: 8,
            weightPlanned: Weight(60, .kilograms),
            setDetails: []
        )
        
        return PortableAppData.Export(
            templateWorkouts: [
                TemplateWorkout.DTO(id2: pushId2, order: 0, name: "Push Day", sortedExercises: [exercise]),
                TemplateWorkout.DTO(id2: legId2, order: 1, name: "Leg Day", sortedExercises: [])
            ],
            historicalWorkouts: [
                HistoricalWorkout.DTO(
                    id2: pastId2,
                    name: "Push Day",
                    startInstant: Date(timeIntervalSince1970: 1_750_000_000),
                    plannedExercises: [exercise],
                    unplannedExercises: []
                )
            ],
            exerciseCatalog: [bench, Exercise.Catalog.Kind("Squat", isBuiltIn: true)]
        )
    }
}
#endif // os(iOS)
