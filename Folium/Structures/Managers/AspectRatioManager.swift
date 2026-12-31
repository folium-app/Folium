//
//  AspectRatioManager.swift
//  Folium
//
//  Created by Jarrod Norwell on 3/7/2026.
//

import Foundation

typealias AspectRatio = (top: (portrait: CGFloat, landscape: CGFloat), bottom: (portrait: CGFloat, landscape: CGFloat))
struct AspectRatioManager {
    static let threeByFour = AspectRatio((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let sixteenByNine = AspectRatio((9.0 / 16.0, 16.0 / 9.0), (9.0 / 16.0, 16.0 / 9.0))
    
    static let cytrus: AspectRatio = ((3.0 / 5.0, 5.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let durian: AspectRatio = ((9.0 / 14.0, 14.0 / 9.0), (9.0 / 14.0, 14.0 / 9.0))
    static let fig: AspectRatio = ((17.0 / 30.0, 30.0 / 17.0), (17.0 / 30.0, 30.0 / 17.0))
    static let kiwi: AspectRatio = ((9.0 / 10.0, 10.0 / 9.0), (9.0 / 10.0, 10.0 / 9.0))
    static let lychee: AspectRatio = ((7.0 / 8.0, 8.0 / 7.0), (7.0 / 8.0, 8.0 / 7.0))
    
    static func aspectRatio(for system: System) -> AspectRatio {
        switch system {
        case .cherry,
                .grape,
                .guava,
                .mandarine,
                .mango,
                .plum,
                .tomato:
            AspectRatioManager.threeByFour
        case .apricot,
                .banana,
                .soursop,
                .strawberry:
            AspectRatioManager.sixteenByNine
        case .cytrus:
            AspectRatioManager.cytrus
        case .durian:
            AspectRatioManager.durian
        case .fig:
            AspectRatioManager.fig
        case .kiwi:
            AspectRatioManager.kiwi
        case .lychee:
            AspectRatioManager.lychee
        }
    }
}
