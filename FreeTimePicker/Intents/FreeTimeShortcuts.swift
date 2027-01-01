//
//  FreeTimeShortcuts.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import AppIntents

/// Makes the intents available in Siri, Spotlight and on the Action button without any setup.
/// The phrases in other languages are in AppShortcuts.strings.
struct FreeTimeShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: FindFreeTimeIntent(),
            phrases: [
                "Find free time in \(.applicationName)",
                "Find free time for \(\.$dateType) in \(.applicationName)"
            ],
            shortTitle: "Find free time",
            systemImageName: "calendar.badge.clock"
        )
        AppShortcut(
            intent: FindNextFreeTimeIntent(),
            phrases: ["Find my next free time in \(.applicationName)"],
            shortTitle: "Next free time",
            systemImageName: "clock"
        )
        AppShortcut(
            intent: OpenFreeTimeIntent(),
            phrases: [
                "Open free time in \(.applicationName)",
                "Open free time for \(\.$period) in \(.applicationName)"
            ],
            shortTitle: "Open free time",
            systemImageName: "calendar"
        )
    }
}
