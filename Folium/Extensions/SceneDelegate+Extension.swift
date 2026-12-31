//
//  SceneDelegate.swift
//  Folium
//
//  Created by Jarrod Norwell on 31/12/2026.
//

import Foundation

extension SceneDelegate {
    func transferApricotKeysToKeysFolder() {
        if let url = Bundle.main.url(forResource: "keys", withExtension: "txt", subdirectory: "system_files/nintendowiiu") {
            let to = URL.documentsDirectory.appending(path: "Apricot/keys.txt")
            if !FileManager.default.fileExists(atPath: to.path) {
                do {
                    let data = try Data(contentsOf: url)
                    try data.write(to: to)
                } catch {
                    print(#file, #function, #line, error, error.localizedDescription)
                }
            }
        }
    }
    
    func transferStrawberryKeysToKeysFolder() {
        if let url = Bundle.main.url(forResource: "prod", withExtension: "keys", subdirectory: "system_files/nintendoswitch") {
            let to = URL.documentsDirectory.appending(path: "Strawberry/keys/prod.keys")
            if !FileManager.default.fileExists(atPath: to.path) {
                do {
                    try FileManager.default.copyItem(at: url, to: to)
                } catch {
                    print(#file, #function, #line, error, error.localizedDescription)
                }
            }
        }
    }
}
