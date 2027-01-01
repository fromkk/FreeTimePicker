//
//  FreeTimeFormatterTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

@testable import Core
import XCTest

final class FreeTimeFormatterTests: XCTestCase {
    private let freeTimes = [
        DateInterval(start: DateCreator.create(year: 2026, month: 12, day: 29, hour: 9, minute: 0), duration: 90 * 60),
        DateInterval(start: DateCreator.create(year: 2026, month: 12, day: 28, hour: 15, minute: 0), duration: 5 * 60 * 60)
    ]

    func testJapaneseMessageIsSorted() {
        let formatter = FreeTimeFormatter(locale: Locale(identifier: "ja_JP"), separator: "〜")
        XCTAssertEqual(formatter.message(for: freeTimes, usesCustomFormat: false), "12/28(月) 15:00〜20:00\n12/29(火) 9:00〜10:30")
        XCTAssertEqual(formatter.duration(5 * 60 * 60), "5時間")
    }

    func testEnglishMessage() {
        let formatter = FreeTimeFormatter(locale: Locale(identifier: "en_US"), separator: " - ")
        // The space before AM and PM is a narrow no-break space on recent versions of iOS.
        let message = formatter.message(for: [freeTimes[1]], usesCustomFormat: false).replacingOccurrences(of: "\u{202F}", with: " ")
        XCTAssertEqual(message, "Mon, 12/28 3:00 PM - 8:00 PM")
    }

    func testPreviewShowsUpToFourFreeTimes() {
        let formatter = FreeTimeFormatter(locale: Locale(identifier: "ja_JP"), separator: "〜")
        let freeTimes = (1 ... 5).map { DateInterval(start: DateCreator.create(year: 2026, month: 12, day: $0, hour: 9, minute: 0), duration: 60 * 60) }

        let four = Array(freeTimes.prefix(4))
        XCTAssertEqual(formatter.preview(for: four, usesCustomFormat: false), .init(text: formatter.message(for: four, usesCustomFormat: false), moreCount: 0))

        // The order of the selection does not matter.
        let five = formatter.preview(for: freeTimes.reversed(), usesCustomFormat: false)
        XCTAssertEqual(five, .init(text: "12/1(火) 9:00〜10:00\n12/2(水) 9:00〜10:00\n12/3(木) 9:00〜10:00", moreCount: 2))
    }
}
