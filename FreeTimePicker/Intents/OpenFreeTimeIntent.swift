//
//  OpenFreeTimeIntent.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import AppIntents

/// Opens the app with the free times of a period.
struct OpenFreeTimeIntent: AppIntent {
    static let title: LocalizedStringResource = "Open free time"
    static let description = IntentDescription("Open free time description")
    /// Replaced by `supportedModes` in iOS 26.
    static let openAppWhenRun = true
    @available(iOS 26.0, macCatalyst 26.0, *)
    static var supportedModes: IntentModes { .foreground }

    @Parameter(title: "Period", default: .thisWeek)
    var period: FreeTimePeriod

    static var parameterSummary: some ParameterSummary {
        Summary("Open free time in \(\.$period)")
    }

    @MainActor
    func perform() async throws -> some IntentResult {
        SceneDelegate.open(period.searchDateType)
        return .result()
    }
}
