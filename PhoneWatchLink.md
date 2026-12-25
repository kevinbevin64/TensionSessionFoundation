# PhoneWatchLink

Sends things between an iPhone app and its Watch app without losing any or handing one over twice. It is a library of its own in this package, with no dependencies.

**The one idea: a letter stays on the sender's disk until the other device says it has it.**

## Using it

```swift
import PhoneWatchLink

@main struct MyApp: App {

    private let courier: Courier<Entry>          // Entry: Codable, Sendable, Identifiable with a UUID

    init() {
        let store = EntryStore()
        courier = Courier(transport: WatchConnectivityTransport()) { entry in
            try store.insertIfAbsent(entry)      // see the two rules
        }
        courier.resume()
    }
}

try courier.send(entry)   // when this returns, the entry is safe
courier.resume()          // also each time the app becomes active
courier.waiting           // what the other device hasn't confirmed
```

Two rules for the closure that saves what arrives:

1. **When it returns, the letter is on disk.** No `Task` and no hop to the main actor for the saving itself. `Data.writeDurably(to:)` does it right. Throw if it fails, and the letter comes again.
2. **It does nothing if that ID is already stored.**

And three for the app:

- Make the courier in the `App`'s initializer, not in a view. The system can launch the app without showing it.
- Make only one. `WCSession` has a single delegate, so it can't be used together with `Companion`.
- In the Watch app, add `.backgroundTask(.watchConnectivity) { await transport.receivePendingContent() }`.

## How it works

1. `send` writes the letter to `outbox/`, then queues it with `transferUserInfo`.
2. The receiver stores the parts, saves the letter, notes its ID in `delivered/`, and only then sends a receipt.
3. The receipt removes the letter from the sender's outbox.
4. `resume` queues whatever is still in the outbox. A repeat is recognized by its ID and only gets a new receipt.

Whatever step is interrupted, one side still has the letter. Letters can arrive in any order.

| Decision | Why |
|---|---|
| Only `transferUserInfo`, no instant messages | The system keeps the queue going while the devices are apart and the apps are closed. |
| Our own outbox and receipts on top | The system's queue doesn't say whether the other app managed to save what it got. |
| Audio goes inside the letter | One mechanism instead of two. Payloads are limited to about 65 kB, so a letter is split into parts of 40 kB. |
| `delivered/` is never emptied | A late duplicate can't bring back something the user deleted. |
| Unknown formats get no receipt | The sender keeps the letter until the other app is updated. |

What it can't do: if the Watch app is deleted, or the Watch is erased or lost, letters that are still waiting are gone.

## Tests

```bash
Scripts/test-phone-watch-link.sh
```

This takes under a minute on a Mac or Linux. `SimulatedLink` stands in for the devices, and loses, repeats, delays and reorders packets. The tests also kill the app before every single disk change, and run 300 random days with crashes, full disks, restarts and lost queues. The Simulator doesn't deliver `transferUserInfo`, so nothing but the checklist below tests `WatchConnectivityTransport`.

## Device checklist

Do this once on a real iPhone and Watch, with a build that isn't attached to Xcode. If everything passes, it doesn't need repeating unless `WatchConnectivityTransport.swift` changes.

**Each row passes only if** every entry is on the iPhone exactly once and, after opening both apps, `waiting` is empty within 2 minutes.

To disconnect, turn off Wi-Fi and Bluetooth in the *Watch's* Settings app, and cellular if it has it. Control Center isn't enough.

| | Do this | It should also |
|---|---|---|
| ☐ 1 | Open both apps. Send 5. | Arrive without reopening anything. |
| ☐ 2 | Put the iPhone app in the background and lock the iPhone. Send 3. | Be there when you open it. |
| ☐ 3 | Restart the iPhone, unlock it, and don't open the app. Send 3. | Be there when you open it. |
| ☐ 4 | Swipe the iPhone app away. Send 3. | Arrive at the latest when you open it. |
| ☐ 5 | Disconnect. Send 1. Reconnect. | Show 1 waiting while disconnected. |
| ☐ 6 | Disconnect. Send 10. Close the Watch app from the app switcher, reopen it, then reconnect. | Still show 10 waiting after reopening. |
| ☐ 7 | Disconnect. Send 5. Restart the Watch and the iPhone. Reconnect. | Still show 5 waiting after the restart. |
| ☐ 8 | Record 45 seconds of audio, which takes 4 parts. Disconnect right after sending, wait a minute, reconnect. | Be complete on the iPhone, up to the last word you said. |
| ☐ 9 | Send 1, and disconnect the moment it shows up on the iPhone. Restart the iPhone and reconnect. | Still be there once. |

Do rows 6 to 9 three times, because timing matters there. Any loss or duplicate fails the whole list. To see what went wrong, filter by the subsystem `PhoneWatchLink` in Console on the Mac.
