//
//  AspectRatioManager.swift
//  Folium
//
//  Created by Jarrod Norwell on 3/7/2026.
//

import Foundation

typealias AspectRatio = (top: (portrait: CGFloat, landscape: CGFloat), bottom: (portrait: CGFloat, landscape: CGFloat))
struct AspectRatioManager {
    static let cherry: AspectRatio = ((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let cytrus: AspectRatio = ((3.0 / 5.0, 5.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let durian: AspectRatio = ((9.0 / 14.0, 14.0 / 9.0), (9.0 / 14.0, 14.0 / 9.0))
    static let grape: AspectRatio = ((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let guava: AspectRatio = ((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let kiwi: AspectRatio = ((9.0 / 10.0, 10.0 / 9.0), (9.0 / 10.0, 10.0 / 9.0))
    static let lychee: AspectRatio = ((7.0 / 8.0, 8.0 / 7.0), (7.0 / 8.0, 8.0 / 7.0))
    static let mandarine: AspectRatio = ((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let mango: AspectRatio = ((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let plum: AspectRatio = ((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    static let tomato: AspectRatio = ((3.0 / 4.0, 4.0 / 3.0), (3.0 / 4.0, 4.0 / 3.0))
    
    static let strawberry: AspectRatio = ((9.0 / 16.0, 16.0 / 9.0), (9.0 / 16.0, 16.0 / 9.0))
    static let fig: AspectRatio = ((17.0 / 30.0, 30.0 / 17.0), (17.0 / 30.0, 30.0 / 17.0))
    static let banana: AspectRatio = ((9.0 / 16.0, 16.0 / 9.0), (9.0 / 16.0, 16.0 / 9.0))
    
    static func aspectRatio(for system: System) -> AspectRatio {
        switch system {
        case .cherry:
            AspectRatioManager.cherry
        case .cytrus:
            AspectRatioManager.cytrus
        case .durian:
            AspectRatioManager.durian
        case .grape:
            AspectRatioManager.grape
        case .guava:
            AspectRatioManager.guava
        case .kiwi:
            AspectRatioManager.kiwi
        case .lychee:
            AspectRatioManager.lychee
        case .mandarine:
            AspectRatioManager.mandarine
        case .mango:
            AspectRatioManager.mango
        case .plum:
            AspectRatioManager.plum
        case .tomato:
            AspectRatioManager.tomato
        case .strawberry:
            AspectRatioManager.strawberry
        case .banana:
            AspectRatioManager.banana
        case .fig:
            AspectRatioManager.fig
        }
    }
}
