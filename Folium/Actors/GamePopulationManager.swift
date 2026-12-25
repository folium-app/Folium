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
    
    init(_ cherrySystem: CherrySystem, _ cytrusSystem: CytrusSystem, _ durianSystem: DurianSystem, _ grapeSystem: GrapeSystem,
         _ guavaSystem: GuavaSystem, _ kiwiSystem: KiwiSystem, _ lycheeSystem: LycheeSystem, _ mandarineSystem: MandarineSystem,
         _ mangoSystem: MangoSystem, _ plumSystem: PlumSystem, _ tomatoSystem: TomatoSystem) {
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
    }
    
    func retrieveGames(for system: System, reinitializingSystem: Bool = false) async -> [LibraryItem] {
        if system == .vion {
            var games: [LibraryItem] = []
            
            for applicationEntry in scan_and_get_apps() {
                let item = VionItem(applicationEntryDetails: ApplicationEntryDetails(applicationEntry: applicationEntry),
                                    system: system)
                
                games.append(.vion(item))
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
                case .vion:
                    break
                }
            }
            
            return games
        }
    }
    
    /*
    func retrieveGames<T>(_ system: System, _ reinitializeSystem: Bool = false) async -> [T] {
        if system == .vion {
            var games: [T] = []
            for app in scan_and_get_apps() {
                let game = VionGame(details: Details(URL(filePath: String(app.title_id))),
                                    vionSystem: vionSystem,
                                    system: system,
                                    boxartURLString: String(app.icon_path))
                
                if let game = game as? T {
                    games.append(game)
                }
            }
            return games
        } else {
            let empty: [T] = []
            var games: [T] = []
            
            guard let documentDirectoryURL = await URL.documentDirectoryURL else {
                return empty
            }
            
            let systemDirectoryURL = documentDirectoryURL.appending(component: await system.string)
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
                switch T.self {
                case is CherryGame.Type:
                    let game = CherryGame(cherrySystem, url, system, cherrySystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await cherrySystem.initializeSystem()
                    }
                case is CytrusGame.Type:
                    let game: CytrusGame = CytrusGame(details: Details(url),
                                                      cytrusSystem: cytrusSystem,
                                                      system: system,
                                                      boxart: await cytrusSystem.boxart(for: url).data)
                    game.details.fileName = await cytrusSystem.title(for: url)
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                case is DurianGame.Type:
                    let game: DurianGame = DurianGame(details: Details(url),
                                                      durianSystem: durianSystem,
                                                      system: system,
                                                      boxartURLString: durianSystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await durianSystem.initializeSystem()
                    }
                case is GrapeGame.Type:
                    let game: GrapeGame = GrapeGame(details: Details(url),
                                                    grapeSystem: grapeSystem,
                                                    system: system,
                                                    boxart: await grapeSystem.boxart(for: url).buffer)
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await grapeSystem.initializeSystem()
                    }
                case is GuavaGame.Type:
                    let game: GuavaGame = GuavaGame(details: Details(url),
                                                    guavaSystem: guavaSystem,
                                                    system: system,
                                                    boxartURLString: guavaSystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await guavaSystem.initializeSystem()
                    }
                case is KiwiGame.Type:
                    let game: KiwiGame = KiwiGame(details: Details(url),
                                                  kiwiSystem: kiwiSystem,
                                                  system: system,
                                                  boxartURLString: kiwiSystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await kiwiSystem.initializeSystem()
                    }
                case is LycheeGame.Type:
                    let game: LycheeGame = LycheeGame(details: Details(url),
                                                      lycheeSystem: lycheeSystem,
                                                      system: system,
                                                      boxartURLString: lycheeSystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await lycheeSystem.initializeSystem()
                    }
                case is MandarineGame.Type:
                    let game: MandarineGame = MandarineGame(details: Details(url),
                                                            mandarineSystem: mandarineSystem,
                                                            system: system,
                                                            boxartURLString: mandarineSystem.boxartURLString(for: url))
                    if url.lowercasedPathExtension == "cue" {
                        game.details.updateSize(mandarineSystem.totalSizeOfFiles(for: url))
                    }
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await mandarineSystem.initializeSystem()
                    }
                case is MangoGame.Type:
                    let game: MangoGame = MangoGame(details: Details(url),
                                                    mangoSystem: mangoSystem,
                                                    system: system,
                                                    boxartURLString: mangoSystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await mangoSystem.initializeSystem()
                    }
                case is PlumGame.Type:
                    let game: PlumGame = PlumGame(details: Details(url),
                                                  plumSystem: plumSystem,
                                                  system: system,
                                                  boxartURLString: plumSystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await plumSystem.initializeSystem()
                    }
                case is TomatoGame.Type:
                    let game: TomatoGame = TomatoGame(details: Details(url),
                                                      tomatoSystem: tomatoSystem,
                                                      system: system,
                                                      boxartURLString: tomatoSystem.boxartURLString(for: url))
                    
                    if let game: T = game as? T {
                        games.append(game)
                    }
                    
                    if reinitializeSystem {
                        await tomatoSystem.initializeSystem()
                    }
                default:
                    break
                }
            }
            
            return games
        }
    }
     */
}
