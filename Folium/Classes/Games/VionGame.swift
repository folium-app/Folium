//
//  VionGame.swift
//  Folium
//
//  Created by Jarrod Norwell on 24/12/2026.
//

import Foundation
import VionBridge

nonisolated
final class VionGame : Game, Comparable, @unchecked Sendable {
    let details: Details
    let system: System
    
    var boxartURLString: String? = nil
    
    init(details: Details, system: System, boxartURLString: String? = nil) {
        self.details = details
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
    
    static func < (lhs: borrowing VionGame, rhs: borrowing VionGame) -> Bool {
        lhs.details.fileName.localizedCaseInsensitiveCompare(rhs.details.fileName) == .orderedAscending
    }
}
