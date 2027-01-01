//
//  URLHandler.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2020/02/24.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Core
import Foundation

enum URLType {
    case searchDateType(SearchDateType)
}

enum URLHandler {
    private static let allowSchemes: [String] = ["pity", "freetimepicker"]
    static func handle(_ url: URL) -> URLType? {
        guard let scheme = url.scheme, allowSchemes.contains(scheme) else {
            return nil
        }

        guard let host = url.host else {
            return nil
        }

        switch host {
        case "search_date_type":
            // The path is the number of the period, such as "/3".
            guard let number = Int(url.path.dropFirst()), (1 ... SearchDateType.allCases.count).contains(number) else {
                return nil
            }
            return .searchDateType(SearchDateType.allCases[number - 1])
        default:
            return nil
        }
    }
}
