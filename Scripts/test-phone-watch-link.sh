#!/bin/sh
# Tests PhoneWatchLink on its own, in seconds, on a Mac or Linux and without a Simulator.
# (`swift test` would build the whole package, which only builds for iOS and watchOS.)
# Extra arguments go to `swift test`, for example: --sanitize=thread
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
work=${TMPDIR:-/tmp}/phone-watch-link-tests
mkdir -p "$work"
rm -rf "$work/Sources" "$work/Tests"
cp -R "$root/Sources/PhoneWatchLink" "$work/Sources"
cp -R "$root/Tests/PhoneWatchLinkTests" "$work/Tests"
cat > "$work/Package.swift" <<'END'
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "PhoneWatchLink",
    platforms: [.macOS(.v15)],
    targets: [
        .target(name: "PhoneWatchLink", path: "Sources"),
        .testTarget(name: "PhoneWatchLinkTests", dependencies: ["PhoneWatchLink"], path: "Tests"),
    ]
)
END
cd "$work" && swift test "$@"
