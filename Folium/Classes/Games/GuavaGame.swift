//
//  GuavaGame.swift
//  Folium
//
//  Created by Jarrod Norwell on 9/12/2026.
//

import Foundation
import Guava

nonisolated
final class GuavaGame : Game, Comparable, @unchecked Sendable {
    let details: Details
    let guavaSystem: GuavaSystem
    let system: System
    
    var boxartURLString: String? = nil
    
    init(details: Details, guavaSystem: GuavaSystem, system: System, boxartURLString: String? = nil) {
        self.details = details
        self.guavaSystem = guavaSystem
        self.system = system
        
        self.boxartURLString = boxartURLString
        super.init()
    }
    
    required init(from decoder: any Decoder) throws {
        fatalError("init(from:) has not been implemented")
    }
    
    var prefix: String {
        details.fileName.prefix(1).capitalized
    }
    
    static func < (lhs: borrowing GuavaGame, rhs: borrowing GuavaGame) -> Bool {
        lhs.details.fileName.localizedCaseInsensitiveCompare(rhs.details.fileName) == .orderedAscending
    }
}
