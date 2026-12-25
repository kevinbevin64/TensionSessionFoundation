import Foundation

public extension Data {

    /// Writes the data so that it survives even a power failure right after this returns.
    /// The file is either complete or absent, never partly written. Missing directories are created.
    ///
    /// Use it in a courier's `save` closure.
    func writeDurably(to url: URL) throws {

        try FileManager.default.createDirectory(
            at: url.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try write(to: url, options: .atomic)

        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }

        #if canImport(Darwin)
        // Unlike `fsync`, this also empties the drive's own cache.
        if fcntl(file.fileDescriptor, F_FULLFSYNC) == 0 { return }
        #endif
        try file.synchronize()
    }
}
