//
//  SelectedSnapshot.swift
//  Folium
//
//  Created by Jarrod Norwell on 21/6/2026.
//

import UniformTypeIdentifiers

enum SelectedSnapshot : Int {
    case application,
         cherry,
         cytrus,
         durian,
         grape,
         guava,
         kiwi,
         lychee,
         mandarine,
         mango,
         plum,
         tomato,
         strawberry,
         banana,
         fig
    
    static func from(integer: Int) -> SelectedSnapshot? {
        switch integer {
        case 0:
            SelectedSnapshot.cherry
        case 1:
            SelectedSnapshot.cytrus
        case 2:
            SelectedSnapshot.durian
        case 3:
            SelectedSnapshot.grape
        case 4:
            SelectedSnapshot.guava
        case 5:
            SelectedSnapshot.kiwi
        case 6:
            SelectedSnapshot.lychee
        case 7:
            SelectedSnapshot.mandarine
        case 8:
            SelectedSnapshot.mango
        case 9:
            SelectedSnapshot.plum
        case 10:
            SelectedSnapshot.tomato
        case 11:
            SelectedSnapshot.strawberry
        case 12:
            SelectedSnapshot.banana
        case 13:
            SelectedSnapshot.fig
        default:
            nil
        }
    }
    
    var string: String {
        switch self {
        case .application:
            "Application"
        case .cherry:
            "Cherry"
        case .cytrus:
            "Cytrus"
        case .durian:
            "Durian"
        case .grape:
            "Grape"
        case .guava:
            "Guava"
        case .kiwi:
            "Kiwi"
        case .lychee:
            "Lychee"
        case .mandarine:
            "Mandarine"
        case .mango:
            "Mango"
        case .plum:
            "Plum"
        case .tomato:
            "Tomato"
        case .strawberry:
            "Strawberry"
        case .banana:
            "Banana"
        case .fig:
            "Fig"
        }
    }
    
    var system: System? {
        switch self {
        case .application:
            nil
        case .cherry:
            System.cherry
        case .cytrus:
            System.cytrus
        case .durian:
            System.durian
        case .grape:
            System.grape
        case .guava:
            System.guava
        case .kiwi:
            System.kiwi
        case .lychee:
            System.lychee
        case .mandarine:
            System.mandarine
        case .mango:
            System.mango
        case .plum:
            System.plum
        case .tomato:
            System.tomato
        case .strawberry:
            System.strawberry
        case .banana:
            System.banana
        case .fig:
            System.fig
        }
    }
    
    var types: Array<UTType> {
        switch self {
        case .application:
            []
        case .cherry:
            Array<UTType>.cherry
        case .cytrus:
            Array<UTType>.cytrus
        case .durian:
            Array<UTType>.durian
        case .grape:
            Array<UTType>.grape
        case .guava:
            Array<UTType>.guava
        case .kiwi:
            Array<UTType>.kiwi
        case .lychee:
            Array<UTType>.lychee
        case .mandarine:
            Array<UTType>.mandarine
        case .mango:
            Array<UTType>.mango
        case .plum:
            Array<UTType>.plum
        case .tomato:
            Array<UTType>.tomato
        case .strawberry:
            Array<UTType>.strawberry
        case .banana:
            Array<UTType>.banana
        case .fig:
            Array<UTType>.fig
        }
    }
    
    var valid: Bool { neq(.application) }
    
    private func neq(_ value: SelectedSnapshot) -> Bool { self != value }
}
