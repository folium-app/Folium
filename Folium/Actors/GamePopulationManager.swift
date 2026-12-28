//
//  GamePopulationManager.swift
//  Folium
//
//  Created by Jarrod Norwell on 17/6/2026.
//

import CoreGraphics
import Foundation

import Cherry
import Cytrus
import Durian
import Grape
import Guava
import Kiwi
import Lychee
import Mandarine
import Mango
import Plum
import Tomato

import LudaraCore
import PPSSPPKit
import VionBridge

// MARK: Finished (3/10/2026)

actor GamePopulationManager {
    private let fileManager = FileManager.default
    
    var cherrySystem: CherrySystem
    var cytrusSystem: CytrusSystem
    var durianSystem: DurianSystem
    var grapeSystem: GrapeSystem
    var guavaSystem: GuavaSystem
    var kiwiSystem: KiwiSystem
    var lycheeSystem: LycheeSystem
    var mandarineSystem: MandarineSystem
    var mangoSystem: MangoSystem
    var plumSystem: PlumSystem
    var tomatoSystem: TomatoSystem
    var strawberrySystem: LudaraEmulator
    var bananaSystem: PSPEmulator
    
    init(_ cherrySystem: CherrySystem, _ cytrusSystem: CytrusSystem, _ durianSystem: DurianSystem, _ grapeSystem: GrapeSystem,
         _ guavaSystem: GuavaSystem, _ kiwiSystem: KiwiSystem, _ lycheeSystem: LycheeSystem, _ mandarineSystem: MandarineSystem,
         _ mangoSystem: MangoSystem, _ plumSystem: PlumSystem, _ tomatoSystem: TomatoSystem, _ strawberrySystem: LudaraEmulator, _ bananaSystem: PSPEmulator) {
        self.cherrySystem = cherrySystem
        self.cytrusSystem = cytrusSystem
        self.durianSystem = durianSystem
        self.grapeSystem = grapeSystem
        self.guavaSystem = guavaSystem
        self.kiwiSystem = kiwiSystem
        self.lycheeSystem = lycheeSystem
        self.mandarineSystem = mandarineSystem
        self.mangoSystem = mangoSystem
        self.plumSystem = plumSystem
        self.tomatoSystem = tomatoSystem
        self.strawberrySystem = strawberrySystem
        self.bananaSystem = bananaSystem
    }
    
    func retrieveGames(for system: System, reinitializingSystem: Bool = false) async -> [LibraryItem] {
        if system == .strawberry {
            var games: [LibraryItem] = []
            
            for applicationEntry in await strawberrySystem.loadGames() {
                let item = StrawberryItem(fileDetails: FileDetails(url: applicationEntry.url),
                                      gameDetails: GameDetails(boxartData: applicationEntry.iconData,
                                                               title: applicationEntry.title),
                                      actorSystem: strawberrySystem,
                                      system: system)
                games.append(.strawberry(item))
            }
            
            return games
        } else if system == .banana {
            var games: [LibraryItem] = []
            
            for applicationEntry in await bananaSystem.loadInstalledGames() {
                let item = BananaItem(fileDetails: FileDetails(url: applicationEntry.url),
                                      gameDetails: GameDetails(boxartData: applicationEntry.iconData,
                                                               title: applicationEntry.title),
                                      actorSystem: bananaSystem,
                                      system: system)
                games.append(.banana(item))
            }
            
            return games
        } else if system == .fig {
            var games: [LibraryItem] = []
            
            for applicationEntry in scan_and_get_apps() {
                let item = FigItem(applicationEntryDetails: ApplicationEntryDetails(applicationEntry: applicationEntry),
                                    system: system)
                
                games.append(.fig(item))
            }
            
            return games
        } else {
            let empty: [LibraryItem] = []
            var games: [LibraryItem] = []
            
            let systemDirectoryURL = URL.documentsDirectory.appending(component: await system.string)
            let gamesDirectoryURL = systemDirectoryURL.appending(component: "games")
            
            guard let directoryEnumerator = fileManager.enumerator(at: gamesDirectoryURL, includingPropertiesForKeys: [.fileSizeKey]) else {
                return empty
            }
            
            let filteredDirectoryEnumeration = directoryEnumerator.filter {
                element in element is URL
            }
            
            guard let filteredAsURLs = filteredDirectoryEnumeration as? [URL] else {
                return empty
            }
            
            let extensions = system.extensions
            let extensionsAsStrings = extensions.map(\.string)
            
            let filteredURLs = filteredAsURLs.filter {
                element in extensionsAsStrings.contains(element.lowercasedPathExtension)
            }
            
            for url in filteredURLs {
                let fileDetails = FileDetails(url: url)
                switch system {
                case .cherry:
                    let item = CherryItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartPath: await cherrySystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName),
                                          actorSystem: cherrySystem,
                                          system: system)
                    games.append(.cherry(item))
                case .cytrus:
                    var item = CytrusItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartData: await cytrusSystem.boxart(for: url).data as Data,
                                                                   title: fileDetails.fileName),
                                          actorSystem: cytrusSystem,
                                          system: system)
                    item.gameDetails.title = await cytrusSystem.title(for: url)
                    games.append(.cytrus(item))
                case .durian:
                    let item = DurianItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartPath: durianSystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName),
                                          actorSystem: durianSystem,
                                          system: system)
                    games.append(.durian(item))
                case .grape:
                    let item = GrapeItem(fileDetails: fileDetails,
                                         gameDetails: GameDetails(cgImage: CGImage.from(rgba32: await grapeSystem.boxart(for: url).buffer, width: 32, height: 32, forDS: true),
                                                                  title: fileDetails.fileName),
                                         actorSystem: grapeSystem,
                                         system: system)
                    games.append(.grape(item))
                case .guava:
                    let item = GuavaItem(fileDetails: fileDetails,
                                         gameDetails: GameDetails(boxartPath: guavaSystem.boxartURLString(for: url),
                                                                  title: fileDetails.fileName),
                                         actorSystem: guavaSystem,
                                         system: system)
                    games.append(.guava(item))
                case .kiwi:
                    let item = KiwiItem(fileDetails: fileDetails,
                                        gameDetails: GameDetails(boxartPath: kiwiSystem.boxartURLString(for: url),
                                                                 title: fileDetails.fileName),
                                        actorSystem: kiwiSystem,
                                        system: system)
                    games.append(.kiwi(item))
                case .lychee:
                    let item = LycheeItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartPath: lycheeSystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName),
                                          actorSystem: lycheeSystem,
                                          system: system)
                    games.append(.lychee(item))
                case .mandarine:
                    var item = MandarineItem(fileDetails: fileDetails,
                                             gameDetails: GameDetails(boxartPath: mandarineSystem.boxartURLString(for: url),
                                                                      title: fileDetails.fileName),
                                             actorSystem: mandarineSystem,
                                             system: system)
                    if url.lowercasedPathExtension == "cue" {
                        item.fileDetails.formattedSize = ByteCountFormatStyle(style: .file).format(Int64(mandarineSystem.totalSizeOfFiles(for: url)))
                    }
                    games.append(.mandarine(item))
                case .mango:
                    let item = MangoItem(fileDetails: fileDetails,
                                         gameDetails: GameDetails(boxartPath: mangoSystem.boxartURLString(for: url),
                                                                  title: fileDetails.fileName),
                                         actorSystem: mangoSystem,
                                         system: system)
                    games.append(.mango(item))
                case .plum:
                    let item = PlumItem(fileDetails: fileDetails,
                                        gameDetails: GameDetails(boxartPath: plumSystem.boxartURLString(for: url),
                                                                 title: fileDetails.fileName),
                                        actorSystem: plumSystem,
                                        system: system)
                    games.append(.plum(item))
                case .tomato:
                    let item = TomatoItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartPath: tomatoSystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName),
                                          actorSystem: tomatoSystem,
                                          system: system)
                    games.append(.tomato(item))
                case .strawberry, .banana, .fig:
                    break
                }
            }
            
            return games
        }
    }
}
