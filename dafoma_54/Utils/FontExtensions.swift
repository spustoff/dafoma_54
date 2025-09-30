//
//  FontExtensions.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

extension Font {
    // iOS 15.6 compatible font system
    static func appFont(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .rounded) -> Font {
        return .system(size: size, weight: weight, design: design)
    }
    
    // Semantic font sizes
    static let appLargeTitle = appFont(size: 34, weight: .bold)
    static let appTitle = appFont(size: 28, weight: .bold)
    static let appTitle2 = appFont(size: 22, weight: .bold)
    static let appTitle3 = appFont(size: 20, weight: .semibold)
    static let appHeadline = appFont(size: 17, weight: .semibold)
    static let appSubheadline = appFont(size: 15, weight: .medium)
    static let appBody = appFont(size: 17, weight: .regular)
    static let appCallout = appFont(size: 16, weight: .regular)
    static let appFootnote = appFont(size: 13, weight: .regular)
    static let appCaption = appFont(size: 12, weight: .regular)
    static let appCaption2 = appFont(size: 11, weight: .regular)
}
