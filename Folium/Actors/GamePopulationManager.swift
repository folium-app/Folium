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

import CemuCore
import LudaraCore
import PPSSPPKit
import RPCS3Kit
import VionBridge

// MARK: Finished (3/10/2026)


@MainActor
final class SoursopLoader {
    static let shared = SoursopLoader()
    private var startTask: Task<Void, Error>?

    func start() async throws {
        if RPCS3Emulator.shared.isStarted { return }
        if let startTask { return try await startTask.value }

        let task = Task { @MainActor in
            let directory = URL.documentsDirectory.appending(component: "Soursop")
            let configuration = RPCS3Configuration()
            configuration.dataDirectory = directory
            configuration.cacheDirectory = directory
            configuration.jitPreparation = .none

            try await withCheckedThrowingContinuation { (done: CheckedContinuation<Void, Error>) in
                RPCS3Emulator.shared.start(with: configuration) { error in
                    if let error { done.resume(throwing: error) } else { done.resume() }
                }
            }
        }
        startTask = task

        do {
            try await task.value
        } catch {
            startTask = nil   // allows another try
            throw error
        }
    }

    func installedGames() async throws -> [RPCS3Game] {
        try await start()
        return try await withCheckedThrowingContinuation { done in
            RPCS3Emulator.shared.installedGames { games, error in
                if let error { done.resume(throwing: error) } else { done.resume(returning: games) }
            }
        }
    }
}

actor GamePopulationManager {
    private let fileManager = FileManager.default
    private var retrievalTasks: [System: Task<[LibraryItem], Never>] = [:]
    
    let apricotSystem: CemuEmulator
    let bananaSystem: PSPEmulator
    let cherrySystem: CherrySystem
    let cytrusSystem: CytrusSystem
    let durianSystem: DurianSystem
    let grapeSystem: GrapeSystem
    let guavaSystem: GuavaSystem
    let kiwiSystem: KiwiSystem
    let lycheeSystem: LycheeSystem
    let mandarineSystem: MandarineSystem
    let mangoSystem: MangoSystem
    let plumSystem: PlumSystem
    let soursopSystem: RPCS3Emulator
    let strawberrySystem: LudaraEmulator
    let tomatoSystem: TomatoSystem
    
    init(_ apricotSystem: CemuEmulator, _ bananaSystem: PSPEmulator, _ cherrySystem: CherrySystem, _ cytrusSystem: CytrusSystem, _ durianSystem: DurianSystem,
         _ grapeSystem: GrapeSystem, _ guavaSystem: GuavaSystem, _ kiwiSystem: KiwiSystem, _ lycheeSystem: LycheeSystem,
         _ mandarineSystem: MandarineSystem, _ mangoSystem: MangoSystem, _ plumSystem: PlumSystem, _ soursopSystem: RPCS3Emulator,
         _ strawberrySystem: LudaraEmulator, _ tomatoSystem: TomatoSystem) {
        self.apricotSystem = apricotSystem
        self.bananaSystem = bananaSystem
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
        self.soursopSystem = soursopSystem
        self.strawberrySystem = strawberrySystem
        self.tomatoSystem = tomatoSystem
    }
    
    func retrieveGames(for system: System, reinitializingSystem: Bool = false) async -> [LibraryItem] {
        if let existingTask = retrievalTasks[system] {
            return await existingTask.value
        }
        
        let task = Task {
            await self.loadGames(for: system, reinitializingSystem: reinitializingSystem)
        }
        
        retrievalTasks[system] = task
        
        let games = await task.value
        
        retrievalTasks[system] = nil
        
        return games
    }
    
    private func loadGames(for system: System, reinitializingSystem: Bool) async -> [LibraryItem] {
        if system == .apricot {
            let empty: [LibraryItem] = []
            var games: [LibraryItem] = []
            
            do {
                for applicationEntry in try await apricotSystem.installedGames() {
                    let item = ApricotItem(fileDetails: FileDetails(url: applicationEntry.fileURL),
                                           gameDetails: GameDetails(cgImage: await apricotSystem.loadIcon(for: applicationEntry)?.cgImage,
                                                                    title: applicationEntry.name,
                                                                    secondaryTitle: applicationEntry.titleIDString),
                                           game: applicationEntry,
                                           actorSystem: apricotSystem,
                                           system: system)
                    games.append(.apricot(item))
                }
                return games
            } catch {
                print(#file, #function, #line, error, error.localizedDescription)
                return empty
            }
        } else if system == .banana {
            var games: [LibraryItem] = []
            
            for applicationEntry in await bananaSystem.loadInstalledGames() {
                let item = BananaItem(fileDetails: FileDetails(url: applicationEntry.url),
                                      gameDetails: GameDetails(boxartData: applicationEntry.iconData,
                                                               title: applicationEntry.title,
                                                               secondaryTitle: ""),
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
        } else if system == .soursop {
            let empty: [LibraryItem] = []
            var games: [LibraryItem] = []
            
            do {
                for applicationEntry in try await SoursopLoader.shared.installedGames() {
                    let url = URL(fileURLWithPath: applicationEntry.path)
                    
                    var item = SoursopItem(fileDetails: FileDetails(url: url),
                                           gameDetails: GameDetails(boxartData: applicationEntry.iconData,
                                                                    title: applicationEntry.title,
                                                                    secondaryTitle: applicationEntry.version),
                                           game: applicationEntry,
                                           actorSystem: soursopSystem,
                                           system: system)
                    let resourceValues = try url.resourceValues(forKeys: [.fileSizeKey])
                    if let fileSize = resourceValues.fileSize {
                        item.fileDetails.formattedSize = ByteCountFormatStyle(style: .file).format(Int64(fileSize))
                    }
                    
                    games.append(.soursop(item))
                }
                
                return games
            } catch {
                print(#file, #function, #line, error, error.localizedDescription)
                return empty
            }
        } else if system == .strawberry {
            var games: [LibraryItem] = []
            
            for applicationEntry in await strawberrySystem.loadGames() {
                let item = StrawberryItem(fileDetails: FileDetails(url: applicationEntry.url),
                                      gameDetails: GameDetails(boxartData: applicationEntry.iconData,
                                                               title: applicationEntry.title,
                                                               secondaryTitle: ""),
                                      actorSystem: strawberrySystem,
                                      system: system)
                games.append(.strawberry(item))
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
                                          gameDetails: GameDetails(boxartPath: cherrySystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName,
                                                                   secondaryTitle: ""),
                                          actorSystem: cherrySystem,
                                          system: system)
                    games.append(.cherry(item))
                case .cytrus:
                    let item = CytrusItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartData: await cytrusSystem.boxart(for: url).data as Data,
                                                                   title: await cytrusSystem.title(for: url),
                                                                   secondaryTitle: ""),
                                          actorSystem: cytrusSystem,
                                          system: system)
                    games.append(.cytrus(item))
                case .durian:
                    let item = DurianItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartPath: durianSystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName,
                                                                   secondaryTitle: ""),
                                          actorSystem: durianSystem,
                                          system: system)
                    games.append(.durian(item))
                case .grape:
                    let item = await GrapeItem(fileDetails: fileDetails,
                                         gameDetails: GameDetails(cgImage: CGImage.from(rgba32: await grapeSystem.boxart(for: url).buffer, width: 32, height: 32, forDS: true),
                                                                  title: fileDetails.fileName,
                                                                  secondaryTitle: ""),
                                         actorSystem: grapeSystem,
                                         system: system)
                    games.append(.grape(item))
                case .guava:
                    let item = GuavaItem(fileDetails: fileDetails,
                                         gameDetails: GameDetails(boxartPath: guavaSystem.boxartURLString(for: url),
                                                                  title: fileDetails.fileName,
                                                                  secondaryTitle: ""),
                                         actorSystem: guavaSystem,
                                         system: system)
                    games.append(.guava(item))
                case .kiwi:
                    let item = KiwiItem(fileDetails: fileDetails,
                                        gameDetails: GameDetails(boxartPath: kiwiSystem.boxartURLString(for: url),
                                                                 title: fileDetails.fileName,
                                                                 secondaryTitle: ""),
                                        actorSystem: kiwiSystem,
                                        system: system)
                    games.append(.kiwi(item))
                case .lychee:
                    let item = LycheeItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartPath: lycheeSystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName,
                                                                   secondaryTitle: ""),
                                          actorSystem: lycheeSystem,
                                          system: system)
                    games.append(.lychee(item))
                case .mandarine:
                    var item = MandarineItem(fileDetails: fileDetails,
                                             gameDetails: GameDetails(boxartPath: mandarineSystem.boxartURLString(for: url),
                                                                      title: fileDetails.fileName,
                                                                      secondaryTitle: ""),
                                             actorSystem: mandarineSystem,
                                             system: system)
                    if url.lowercasedPathExtension == "cue" {
                        item.fileDetails.formattedSize = ByteCountFormatStyle(style: .file).format(Int64(mandarineSystem.totalSizeOfFiles(for: url)))
                    }
                    games.append(.mandarine(item))
                case .mango:
                    let item = MangoItem(fileDetails: fileDetails,
                                         gameDetails: GameDetails(boxartPath: mangoSystem.boxartURLString(for: url),
                                                                  title: fileDetails.fileName,
                                                                  secondaryTitle: ""),
                                         actorSystem: mangoSystem,
                                         system: system)
                    games.append(.mango(item))
                case .plum:
                    let item = PlumItem(fileDetails: fileDetails,
                                        gameDetails: GameDetails(boxartPath: plumSystem.boxartURLString(for: url),
                                                                 title: fileDetails.fileName,
                                                                 secondaryTitle: ""),
                                        actorSystem: plumSystem,
                                        system: system)
                    games.append(.plum(item))
                case .tomato:
                    let item = TomatoItem(fileDetails: fileDetails,
                                          gameDetails: GameDetails(boxartPath: tomatoSystem.boxartURLString(for: url),
                                                                   title: fileDetails.fileName,
                                                                   secondaryTitle: ""),
                                          actorSystem: tomatoSystem,
                                          system: system)
                    games.append(.tomato(item))
                case .apricot, .banana, .fig, .soursop, .strawberry:
                    break
                }
            }
            
            switch system {
            case .cherry:
                if reinitializingSystem {
                    await cherrySystem.initializeSystem()
                }

            case .cytrus:
                if !reinitializingSystem {
                    await cytrusSystem.initializeSystem()
                }

            case .durian:
                if reinitializingSystem {
                    await durianSystem.initializeSystem()
                }

            case .grape:
                if reinitializingSystem {
                    await grapeSystem.initializeSystem()
                }

            case .guava:
                if reinitializingSystem {
                    await guavaSystem.initializeSystem()
                }

            case .kiwi:
                if reinitializingSystem {
                    await kiwiSystem.initializeSystem()
                }

            case .lychee:
                if reinitializingSystem {
                    await lycheeSystem.initializeSystem()
                }

            case .mandarine:
                if reinitializingSystem {
                    await mandarineSystem.initializeSystem()
                }

            case .mango:
                if reinitializingSystem {
                    await mangoSystem.initializeSystem()
                }

            case .plum:
                if reinitializingSystem {
                    await plumSystem.initializeSystem()
                }

            case .tomato:
                if reinitializingSystem {
                    await tomatoSystem.initializeSystem()
                }

            default:
                break
            }
            
            return games
        }
    }
}
