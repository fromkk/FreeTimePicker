//
//  DetailViewModel.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/12.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Core
import Foundation

struct DetailViewModel {
    let text: String

    init(dates: [(Date, Date)]) {
        text = FreeTimeConverter(dates: dates).toString()
    }
}
