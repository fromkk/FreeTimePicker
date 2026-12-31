//
//  Colors.swift
//  UI
//
//  Created by Kazuya Ueoka on 2020/02/09.
//  Copyright © 2020 fromKK. All rights reserved.
//

import UIKit

public enum Colors {
    public static let link: UIColor = UIColor(named: "link", in: Bundle(for: UI.self), compatibleWith: nil)!

    /// The background of screens.
    public static let ground = dynamic(light: 0xF3FAF6, dark: 0x0B1D21)
    /// Buttons and the selected free times.
    public static let accent = dynamic(light: 0xB52C3A, dark: 0xE8555F)
    /// Hours that are not free.
    public static let busy = dynamic(light: 0x5BC7D3, dark: 0x2F8C98)
    /// Free hours, drawn over `busy`.
    public static let free = dynamic(light: 0xE4F4EF, dark: 0x0F2A30)

    private static func dynamic(light: Int, dark: Int) -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? color(dark) : color(light) }
    }

    private static func color(_ hex: Int) -> UIColor {
        UIColor(
            red: CGFloat(hex >> 16 & 0xFF) / 255,
            green: CGFloat(hex >> 8 & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
