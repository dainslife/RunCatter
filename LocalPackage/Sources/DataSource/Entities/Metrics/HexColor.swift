/*
 HexColor.swift
 DataSource

 Created by Takuto Nakamura on 2026/12/12.
 Copyright 2026 Kyome22 (Takuto Nakamura)

 Licensed under the Apache License, Version 2.0 (the "License");
 you may not use this file except in compliance with the License.
 You may obtain a copy of the License at

 http://www.apache.org/licenses/LICENSE-2.0

 Unless required by applicable law or agreed to in writing, software
 distributed under the License is distributed on an "AS IS" BASIS,
 WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 See the License for the specific language governing permissions and
 limitations under the License.
 */

import Foundation

public struct HexColor: Sendable, Equatable {
    public let red: Double
    public let green: Double
    public let blue: Double

    public var string: String {
        String(format: "#%02X%02X%02X", Self.byte(red), Self.byte(green), Self.byte(blue))
    }

    public init(red: Double, green: Double, blue: Double) {
        self.red = red
        self.green = green
        self.blue = blue
    }

    public init?(_ string: String) {
        let trimmed = string.trimmingCharacters(in: .whitespaces)
        let value = trimmed.hasPrefix("#") ? String(trimmed.dropFirst()) : trimmed
        guard value.count == 6, let rgb = UInt64(value, radix: 16) else { return nil }
        red = Double((rgb >> 16) & 0xFF) / 255.0
        green = Double((rgb >> 8) & 0xFF) / 255.0
        blue = Double(rgb & 0xFF) / 255.0
    }

    private static func byte(_ component: Double) -> Int {
        guard component.isFinite else { return .zero }
        return Int(round(min(1.0, max(0.0, component)) * 255.0))
    }
}
