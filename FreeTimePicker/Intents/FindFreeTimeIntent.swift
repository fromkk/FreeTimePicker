//
//  FindFreeTimeIntent.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2027/01/01.
//  Copyright © 2027 fromKK. All rights reserved.
//

import AppIntents
import Core
import SwiftUI

/// Finds the free times of a period, and returns the text to send.
struct FindFreeTimeIntent: AppIntent, CustomIntentMigratedAppIntent {
    /// Shortcuts made with the SiriKit intent of 1.0 run this intent. They also need the name and the cases of `dateType`.
    static let intentClassName = "FreeTimePickerIntent"

    static let title: LocalizedStringResource = "Find free time"
    static let description = IntentDescription("Find free time description")
    /// Free times tell when the user is away or busy.
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @Parameter(title: "Period", default: .today)
    var dateType: FreeTimePeriod

    static var parameterSummary: some ParameterSummary {
        Summary("Find free time in \(\.$dateType)")
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog & ShowsSnippetView {
        let days = try await FreeTimeSearch().findingDays(in: dateType)
        let message = days.isEmpty ? "" : FreeTimeFormatter().message(for: days.flatMap(\.freeTimes))
        // Siri can speak another language than the app, so it has to translate the period as well.
        let period = dateType.title
        let dialog: IntentDialog = days.isEmpty
            ? "No free time in \(period)"
            : IntentDialog(full: "Free time in \(period):\n\(message)", supporting: "Free time in \(period)")
        return .result(value: message, dialog: dialog, view: FreeTimeSnippetView(days: days))
    }
}

/// Returns the next free time with its start and end, for the actions that follow in a shortcut.
struct FindNextFreeTimeIntent: AppIntent {
    static let title: LocalizedStringResource = "Find next free time"
    static let description = IntentDescription("Find next free time description")
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    func perform() async throws -> some IntentResult & ReturnsValue<FreeTimeEntity> & ProvidesDialog {
        // Without a free time there is nothing for the following actions to use, so the shortcut stops here.
        guard let freeTime = try await FreeTimeSearch().findingNext() else { throw FreeTimeIntentError.noUpcomingFreeTime }
        let entity = FreeTimeEntity(freeTime)
        return .result(value: entity, dialog: "Your next free time is \(entity.text)")
    }
}

struct FreeTimeEntity: TransientAppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Free time"

    @Property(title: "Start")
    var start: Date

    @Property(title: "End")
    var end: Date

    @Property(title: "Text to send")
    var text: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(text)")
    }

    init() {
        start = .distantPast
        end = .distantPast
        text = ""
    }

    init(_ freeTime: DateInterval) {
        self.init()
        start = freeTime.start
        end = freeTime.end
        text = FreeTimeFormatter().message(for: [freeTime])
    }
}

enum FreeTimeIntentError: Error, CustomLocalizedStringResourceConvertible {
    case noAccess
    case noUpcomingFreeTime

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .noAccess: "Allow access in the app"
        case .noUpcomingFreeTime: "No upcoming free time"
        }
    }
}

private extension FreeTimeSearch {
    func findingDays(in period: FreeTimePeriod) async throws -> [FreeDay] {
        try await explainingFailure { try await days(in: period.searchDateType) }
    }

    func findingNext() async throws -> DateInterval? {
        try await explainingFailure { try await next() }
    }

    /// Siri and Shortcuts only show the messages of errors made for them.
    private func explainingFailure<T>(_ search: () async throws -> T) async throws -> T {
        do {
            return try await search()
        } catch Failure.noAccess {
            throw FreeTimeIntentError.noAccess
        }
    }
}
