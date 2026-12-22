//
//  WorkoutSplitMigration+Backup.swift
//  TensionSessionFoundation
//
//  Created by Kevin on 12/22/26.
//

import CoreData
import Foundation

extension WorkoutSplitMigration {
    
    static let backupFolderName = "Backup Before Workout Split"
    
    static func backUpStoreIfNeeded(at storeURL: URL) {
        
        do {
            try backUpStore(at: storeURL)
        } catch {
            print("Could not back up the store: \(error)")
        }
    }
    
    private static func backUpStore(at storeURL: URL) throws {
        
        let fileManager = FileManager.default
        let folder = storeURL.deletingLastPathComponent()
        let backupFolder = folder.appending(path: backupFolderName, directoryHint: .isDirectory)
        
        guard fileManager.fileExists(atPath: storeURL.path(percentEncoded: false)),
              fileManager.fileExists(atPath: backupFolder.path(percentEncoded: false)) == false,
              try isStoreFromBeforeSplit(at: storeURL) else {
            return
        }
        
        let unfinishedFolder = folder.appending(
            path: backupFolderName + " (Unfinished)",
            directoryHint: .isDirectory
        )
        try? fileManager.removeItem(at: unfinishedFolder)
        try fileManager.createDirectory(at: unfinishedFolder, withIntermediateDirectories: true)
        
        for suffix in ["", "-wal", "-shm"] {
            
            let fileName = storeURL.lastPathComponent + suffix
            let file = folder.appending(path: fileName)
            guard fileManager.fileExists(atPath: file.path(percentEncoded: false)) else { continue }
            try fileManager.copyItem(at: file, to: unfinishedFolder.appending(path: fileName))
        }
        
        try fileManager.moveItem(at: unfinishedFolder, to: backupFolder)
    }
    
    private static func isStoreFromBeforeSplit(at storeURL: URL) throws -> Bool {
        
        let metadata = try NSPersistentStoreCoordinator.metadataForPersistentStore(
            type: .sqlite,
            at: storeURL
        )
        let entities = metadata[NSStoreModelVersionHashesKey] as? [String: Any] ?? [:]
        
        return entities["TemplateWorkout"] == nil
    }
}
