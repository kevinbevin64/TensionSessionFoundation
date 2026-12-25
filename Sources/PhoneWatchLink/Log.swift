#if canImport(os)
import os

private let logger = Logger(subsystem: "PhoneWatchLink", category: "Courier")

/// Shows up in Console on the Mac under the subsystem "PhoneWatchLink".
func log(_ message: String) {
    logger.notice("\(message, privacy: .public)")
}
#else
func log(_ message: String) {}
#endif
