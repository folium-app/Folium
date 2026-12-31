//
//  SelectedSnapshot.swift
//  Folium
//
//  Created by Jarrod Norwell on 21/6/2026.
//

import UniformTypeIdentifiers

enum SelectedSnapshot : Int {
    case application,
         apricot,
         banana,
         cherry,
         cytrus,
         durian,
         fig,
         grape,
         guava,
         kiwi,
         lychee,
         mandarine,
         mango,
         plum,
         soursop,
         strawberry,
         tomato
    
    static func from(integer: Int) -> SelectedSnapshot? {
        switch integer {
        case 0:
            SelectedSnapshot.apricot
        case 1:
            SelectedSnapshot.banana
        case 2:
            SelectedSnapshot.cherry
        case 3:
            SelectedSnapshot.cytrus
        case 4:
            SelectedSnapshot.durian
        case 5:
            SelectedSnapshot.fig
        case 6:
            SelectedSnapshot.grape
        case 7:
            SelectedSnapshot.guava
        case 8:
            SelectedSnapshot.kiwi
        case 9:
            SelectedSnapshot.lychee
        case 10:
            SelectedSnapshot.mandarine
        case 11:
            SelectedSnapshot.mango
        case 12:
            SelectedSnapshot.plum
        case 13:
            SelectedSnapshot.soursop
        case 14:
            SelectedSnapshot.strawberry
        case 15:
            SelectedSnapshot.tomato
        default:
            nil
        }
    }
    
    var string: String {
        switch self {
        case .application:
            "Application"
        case .apricot:
            "Apricot"
        case .banana:
            "Banana"
        case .cherry:
            "Cherry"
        case .cytrus:
            "Cytrus"
        case .durian:
            "Durian"
        case .fig:
            "Fig"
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
        case .soursop:
            "Soursop"
        case .strawberry:
            "Strawberry"
        case .tomato:
            "Tomato"
        }
    }
    
    var system: System? {
        switch self {
        case .application:
            nil
        case .apricot:
            System.apricot
        case .banana:
            System.banana
        case .cherry:
            System.cherry
        case .cytrus:
            System.cytrus
        case .durian:
            System.durian
        case .fig:
            System.fig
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
        case .soursop:
            System.soursop
        case .strawberry:
            System.strawberry
        case .tomato:
            System.tomato
        }
    }
    
    var types: Array<UTType> {
        switch self {
        case .application:
            []
        case .apricot:
            Array<UTType>.apricot
        case .banana:
            Array<UTType>.banana
        case .cherry:
            Array<UTType>.cherry
        case .cytrus:
            Array<UTType>.cytrus
        case .durian:
            Array<UTType>.durian
        case .fig:
            Array<UTType>.fig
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
        case .soursop:
            Array<UTType>.soursop
        case .strawberry:
            Array<UTType>.strawberry
        case .tomato:
            Array<UTType>.tomato
        }
    }
    
    var valid: Bool { neq(.application) }
    
    private func neq(_ value: SelectedSnapshot) -> Bool { self != value }
}
