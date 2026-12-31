//
//  JapaneseHolidaysTests.swift
//  CoreTests
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

@testable import Core
import XCTest

final class JapaneseHolidaysTests: XCTestCase {
    /// The dates published by the Cabinet Office for 2026 and 2027.
    func testHolidaysOfYears() {
        XCTAssertEqual(holidays(of: 2026), [
            "1/1 元日", "1/12 成人の日", "2/11 建国記念の日", "2/23 天皇誕生日", "3/20 春分の日", "4/29 昭和の日",
            "5/3 憲法記念日", "5/4 みどりの日", "5/5 こどもの日", "5/6 振替休日", "7/20 海の日", "8/11 山の日",
            "9/21 敬老の日", "9/22 国民の休日", "9/23 秋分の日", "10/12 スポーツの日", "11/3 文化の日", "11/23 勤労感謝の日"
        ])
        XCTAssertEqual(holidays(of: 2027), [
            "1/1 元日", "1/11 成人の日", "2/11 建国記念の日", "2/23 天皇誕生日", "3/21 春分の日", "3/22 振替休日", "4/29 昭和の日",
            "5/3 憲法記念日", "5/4 みどりの日", "5/5 こどもの日", "7/19 海の日", "8/11 山の日",
            "9/20 敬老の日", "9/23 秋分の日", "10/11 スポーツの日", "11/3 文化の日", "11/23 勤労感謝の日"
        ])
    }

    private func holidays(of year: Int) -> [String] {
        let calendar = Calendar(identifier: .gregorian)
        let start = DateCreator.create(year: year, month: 1, day: 1, hour: 12, minute: 0)
        return (0 ..< 366).compactMap { offset in
            let date = calendar.date(byAdding: .day, value: offset, to: start)!
            let components = calendar.dateComponents([.year, .month, .day], from: date)
            guard components.year == year, let name = JapaneseHolidays.name(for: date) else { return nil }
            return "\(components.month!)/\(components.day!) \(name)"
        }
    }
}
