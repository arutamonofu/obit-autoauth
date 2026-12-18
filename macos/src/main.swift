import AppKit
import Foundation

let args = Array(CommandLine.arguments.dropFirst())
let cmd = args.first?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""

let bundleId = Bundle.main.bundleIdentifier ?? AppDelegate.bundleId
let currentPid = ProcessInfo.processInfo.processIdentifier
let others = NSRunningApplication.runningApplications(withBundleIdentifier: bundleId)
    .filter { $0.processIdentifier != currentPid }

if cmd == "--status" {
    let home = FileManager.default.homeDirectoryForCurrentUser
    let stateUrl = home.appendingPathComponent("Library/Logs/ObitAutoAuth/state.txt")
    print("Running: \(others.isEmpty ? "no" : "yes")")
    if let text = try? String(contentsOf: stateUrl, encoding: .utf8) {
        print(text, terminator: "")
    }
    exit(0)
}

if !others.isEmpty {
    let notifName: Notification.Name
    if cmd == "--hide-tray" || cmd == "--headless" {
        notifName = AppDelegate.hideTrayNotificationName
    } else if cmd == "--now" {
        notifName = AppDelegate.checkNowNotificationName
    } else if cmd == "--quit" {
        notifName = AppDelegate.quitNotificationName
    } else {
        notifName = AppDelegate.wakeNotificationName
    }
    DistributedNotificationCenter.default().postNotificationName(
        notifName,
        object: nil,
        userInfo: nil,
        deliverImmediately: true
    )
    exit(0)
}

if cmd == "--quit" {
    exit(0)
}

var trayOverride: Bool? = nil
if cmd == "--headless" || cmd == "--hide-tray" {
    trayOverride = false
} else if cmd == "--show-tray" {
    trayOverride = true
}

let app = NSApplication.shared
let delegate = AppDelegate(trayOverride: trayOverride)
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
