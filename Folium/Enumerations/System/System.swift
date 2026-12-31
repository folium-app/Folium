//
//  System.swift
//  Folium
//
//  Created by Jarrod Norwell on 17/6/2026.
//

import Foundation

enum System : String, CaseIterable, Codable, Hashable, Sendable {
    case apricot = "Apricot"
    case banana = "Banana"
    case cherry = "Cherry"
    case cytrus = "Cytrus"
    case durian = "Durian"
    case fig = "Fig"
    case grape = "Grape"
    case guava = "Guava"
    case kiwi = "Kiwi"
    case lychee = "Lychee"
    case mandarine = "Mandarine"
    case mango = "Mango"
    case plum = "Plum"
    case soursop = "Soursop"
    case strawberry = "Strawberry"
    case tomato = "Tomato"
    
    var console: String {
        switch self {
        case .apricot:
            "Nintendo Wii-U"
        case .banana:
            "PlayStation Portable"
        case .cherry:
            "ColecoVision"
        case .cytrus:
            "Nintendo 3DS"
        case .durian:
            "WonderSwan"
        case .fig:
            "PlayStation Vita"
        case .grape:
            "Nintendo DS"
        case .guava:
            "PC Engine"
        case .kiwi:
            "Game Boy"
        case .lychee:
            "Super Nintendo Entertainment System"
        case .mandarine:
            "PlayStation 1"
        case .mango:
            "Nintendo Entertainment System"
        case .plum:
            "SEGA Genesis"
        case .soursop:
            "PlayStation 3"
        case .strawberry:
            "Nintendo Switch"
        case .tomato:
            "Game Boy Advance"
        }
    }
    
    var consoleShort: String {
        switch self {
        case .apricot:
            "WII-U"
        case .banana:
            "PSP"
        case .cherry:
            "CV"
        case .cytrus:
            "3DS"
        case .durian:
            "WS"
        case .fig:
            "PSV"
        case .grape:
            "NDS"
        case .guava:
            "PCE"
        case .kiwi:
            "GB"
        case .lychee:
            "SNES"
        case .mandarine:
            "PS1"
        case .mango:
            "NES"
        case .plum:
            "GEN & MD"
        case .soursop:
            "PS3"
        case .strawberry:
            "NS"
        case .tomato:
            "GBA"
        }
    }
    
    nonisolated var extensions: [Extension] {
        switch self {
        case .apricot:
            Extension.apricot
        case .banana:
            Extension.banana
        case .cherry:
            Extension.cherry
        case .cytrus:
            Extension.cytrus
        case .durian:
            Extension.durian
        case .fig:
            Extension.fig
        case .grape:
            Extension.grape
        case .guava:
            Extension.guava
        case .kiwi:
            Extension.kiwi
        case .lychee:
            Extension.lychee
        case .mandarine:
            Extension.mandarine
        case .mango:
            Extension.mango
        case .plum:
            Extension.plum
        case .soursop:
            Extension.soursop
        case .strawberry:
            Extension.strawberry
        case .tomato:
            Extension.tomato
        }
    }
    
    var features: [Feature] {
        switch self {
        case .apricot,
                .banana,
                .cherry,
                .cytrus,
                .durian,
                .fig,
                .grape,
                .guava,
                .kiwi,
                .lychee,
                .mandarine,
                .mango,
                .plum,
                .soursop,
                .strawberry,
                .tomato:
            [
                .gameController
            ]
        }
    }
    
    var isNintendo: Bool {
        switch self {
        case .banana,
                .cherry,
                .durian,
                .fig,
                .guava,
                .mandarine,
                .plum,
                .soursop:
            false
        case .apricot,
                .cytrus,
                .grape,
                .kiwi,
                .lychee,
                .mango,
                .tomato,
                .strawberry:
            true
        }
    }
    
    var string: String { rawValue }
    
    static let systems: [System] = System.allCases
    static let systemsStrings: [String] = systems.map(\.string)
}
