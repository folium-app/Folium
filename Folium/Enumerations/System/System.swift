//
//  System.swift
//  Folium
//
//  Created by Jarrod Norwell on 17/6/2026.
//

import Foundation

enum System : String, CaseIterable, Codable, Hashable, Sendable {
    case cherry = "Cherry"
    case cytrus = "Cytrus"
    case durian = "Durian"
    case grape = "Grape"
    case guava = "Guava"
    case kiwi = "Kiwi"
    case lychee = "Lychee"
    case mandarine = "Mandarine"
    case mango = "Mango"
    case plum = "Plum"
    case tomato = "Tomato"
    
    case vion = "Vion"
    
    var console: String {
        switch self {
        case .cherry:
            "ColecoVision"
        case .cytrus:
            "Nintendo 3DS"
        case .durian:
            "WonderSwan"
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
        case .tomato:
            "Game Boy Advance"
            
        case .vion:
            "PlayStation Vita"
        }
    }
    
    var consoleShort: String {
        switch self {
        case .cherry:
            "CV"
        case .cytrus:
            "3DS"
        case .durian:
            "WS"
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
        case .tomato:
            "GBA"
            
        case .vion:
            "PSV"
        }
    }
    
    nonisolated var extensions: [Extension] {
        switch self {
        case .cherry:
            Extension.cherry
        case .cytrus:
            Extension.cytrus
        case .durian:
            Extension.durian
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
        case .tomato:
            Extension.tomato
            
        case .vion:
            Extension.vion
        }
    }
    
    var features: [Feature] {
        switch self {
        case  .cherry,
                .cytrus,
                .durian,
                .grape,
                .guava,
                .kiwi,
                .lychee,
                .mandarine,
                .mango,
                .plum,
                .tomato,
                
                .vion:
            [
                .gameController
            ]
        }
    }
    
    var isNintendo: Bool {
        switch self {
        case .cherry,
                .durian,
                .guava,
                .mandarine,
                .plum,
                
                .vion:
            false
        case .cytrus,
                .grape,
                .kiwi,
                .lychee,
                .mango,
                .tomato:
            true
        }
    }
    
    var string: String { rawValue }
    
    static let systems: [System] = System.allCases
    static let systemsStrings: [String] = systems.map(\.string)
}
