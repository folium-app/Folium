//
//  LibraryItem.swift
//  Folium
//
//  Created by Jarrod Norwell on 24/12/2026.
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

@preconcurrency import CemuCore
@preconcurrency import LudaraCore
@preconcurrency import PPSSPPKit
@preconcurrency import RPCS3Kit
import VionBridge


nonisolated struct CemuGameSnapshot : Sendable {
    let titleID: UInt64
    let titleIDString: String
    let name: String
    let fileURL: URL
    let region: CemuGameRegion
    let version: UInt
    let hasUpdate: Bool
    let hasDLC: Bool

    init(_ game: CemuGame) {
        titleID = game.titleID
        titleIDString = game.titleIDString
        name = game.name
        fileURL = game.fileURL
        region = game.region
        version = game.version
        hasUpdate = game.hasUpdate
        hasDLC = game.hasDLC
    }
}

nonisolated struct FileDetails : Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileExtension,
        fileName: String
    var formattedSize: String
    let url: URL
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing FileDetails, rhs: borrowing FileDetails) -> Bool {
        lhs.id == rhs.id
    }
    
    init(fileExtension: String, fileName: String, formattedSize: String, url: URL) {
        self.fileExtension = fileExtension
        self.fileName = fileName
        self.formattedSize = formattedSize
        self.url = url
    }
    
    init(url: URL) {
        let formatter = ByteCountFormatStyle(style: .file)
        
        fileExtension = url.lowercasedPathExtension
        fileName = url.deletingPathExtension().lastPathComponent
            .replacingOccurrences(of: #"\s*\([^)]*\)"#, with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        do {
            let resourceValues = try url.resourceValues(forKeys: [.fileSizeKey])
            formattedSize = if let fileSize = resourceValues.fileSize {
                formatter.format(Int64(fileSize))
            } else {
                formatter.format(0)
            }
        } catch {
            formattedSize = formatter.format(0)
        }
        
        self.url = url
    }
    
    var uppercasedFileExtension: String { fileExtension.uppercased() }
    
    var fileNameWithoutSpaces: String { fileName.replacingOccurrences(of: " ", with: "_") }
    var lowercasedFileNameWithoutSpaces: String { fileNameWithoutSpaces.lowercased() }
}

nonisolated struct GameDetails : Hashable & Identifiable & Sendable {
    let id = UUID()
    
    var boxartData: Data? // Cytrus
    var boxartPath: String?
    var cgImage: CGImage?
    var title, secondaryTitle: String
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing GameDetails, rhs: borrowing GameDetails) -> Bool {
        lhs.id == rhs.id
    }
    
    init(boxartData: Data? = nil, boxartPath: String? = nil, cgImage: CGImage? = nil, title: String, secondaryTitle: String) {
        self.boxartData = boxartData
        self.boxartPath = boxartPath
        self.cgImage = cgImage
        self.title = title
        self.secondaryTitle = secondaryTitle
    }
    
    var prefix: String { title.prefix(1).uppercased() }
}

nonisolated struct ApplicationEntryDetails : Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let applicationVersion,
        category,
        contentIdentifier,
        additionalContent,
        savedata,
        parentalLevel,
        sTitle,
        title,
        titleIdentifier,
        path,
        iconPath: String
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing ApplicationEntryDetails, rhs: borrowing ApplicationEntryDetails) -> Bool {
        lhs.id == rhs.id
    }
    
    init(applicationEntry: ApplicationEntry) {
        self.applicationVersion = String(applicationEntry.app_ver)
        self.category = String(applicationEntry.category)
        self.contentIdentifier = String(applicationEntry.content_id)
        self.additionalContent = String(applicationEntry.addcont)
        self.savedata = String(applicationEntry.savedata)
        self.parentalLevel = String(applicationEntry.parental_level)
        self.sTitle = String(applicationEntry.stitle)
        self.title = String(applicationEntry.title)
        self.titleIdentifier = String(applicationEntry.title_id)
        self.path = String(applicationEntry.path)
        self.iconPath = String(applicationEntry.icon_path)
    }
    
    var formattedSize: String {
        ByteCountFormatStyle(style: .file).format(app_size(std.string(path), std.string(titleIdentifier)))
    }
    
    var lowercasedTitle: String { title.lowercased() }
    var lowercasedTitleWithoutSpaces: String { lowercasedTitle.trimmingCharacters(in: .whitespacesAndNewlines) }
    
    var prefix: String { title.prefix(1).uppercased() }
}

nonisolated struct ApricotItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let game: CemuGame
    
    let actorSystem: CemuEmulator
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing ApricotItem, rhs: borrowing ApricotItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, game: CemuGame, actorSystem: CemuEmulator, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.game = game
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct BananaItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: PSPEmulator
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing BananaItem, rhs: borrowing BananaItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: PSPEmulator, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct CherryItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: CherrySystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing CherryItem, rhs: borrowing CherryItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: CherrySystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct CytrusItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    var gameDetails: GameDetails
    
    let actorSystem: CytrusSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing CytrusItem, rhs: borrowing CytrusItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: CytrusSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct DurianItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: DurianSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing DurianItem, rhs: borrowing DurianItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: DurianSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct FigItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let applicationEntryDetails: ApplicationEntryDetails
    
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing FigItem, rhs: borrowing FigItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.applicationEntryDetails.title.localizedCaseInsensitiveCompare(rhs.applicationEntryDetails.title) == .orderedAscending
    }
    
    init(applicationEntryDetails: ApplicationEntryDetails, system: System) {
        self.applicationEntryDetails = applicationEntryDetails
        self.system = system
    }
}

nonisolated struct GrapeItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: GrapeSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing GrapeItem, rhs: borrowing GrapeItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: GrapeSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct GuavaItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: GuavaSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing GuavaItem, rhs: borrowing GuavaItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: GuavaSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct KiwiItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: KiwiSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing KiwiItem, rhs: borrowing KiwiItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: KiwiSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct LycheeItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: LycheeSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing LycheeItem, rhs: borrowing LycheeItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: LycheeSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct MandarineItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    var fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: MandarineSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing MandarineItem, rhs: borrowing MandarineItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: MandarineSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct MangoItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: MangoSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing MangoItem, rhs: borrowing MangoItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: MangoSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct PlumItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: PlumSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing PlumItem, rhs: borrowing PlumItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: PlumSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct TomatoItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: TomatoSystem
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing TomatoItem, rhs: borrowing TomatoItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: TomatoSystem, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated struct SoursopItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    var fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let game: RPCS3Game
    
    let actorSystem: RPCS3Emulator
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing SoursopItem, rhs: borrowing SoursopItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, game: RPCS3Game, actorSystem: RPCS3Emulator, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.game = game
        self.actorSystem = actorSystem
        self.system = system
    }
}


nonisolated struct StrawberryItem : Comparable, Hashable & Identifiable & Sendable {
    let id = UUID()
    
    let fileDetails: FileDetails
    let gameDetails: GameDetails
    
    let actorSystem: LudaraEmulator
    let system: System
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing StrawberryItem, rhs: borrowing StrawberryItem) -> Bool {
        lhs.id == rhs.id
    }
    
    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.gameDetails.title.localizedCaseInsensitiveCompare(rhs.gameDetails.title) == .orderedAscending
    }
    
    init(fileDetails: FileDetails, gameDetails: GameDetails, actorSystem: LudaraEmulator, system: System) {
        self.fileDetails = fileDetails
        self.gameDetails = gameDetails
        self.actorSystem = actorSystem
        self.system = system
    }
}

nonisolated enum LibraryItem : Hashable & Identifiable & Sendable {
    var id: String {
        switch self {
        case .apricot(let item):
            item.gameDetails.id.uuidString
        case .banana(let item):
            item.gameDetails.id.uuidString
        case .cherry(let item):
            item.gameDetails.id.uuidString
        case .cytrus(let item):
            item.gameDetails.id.uuidString
        case .durian(let item):
            item.gameDetails.id.uuidString
        case .fig(let item):
            item.applicationEntryDetails.id.uuidString
        case .grape(let item):
            item.gameDetails.id.uuidString
        case .guava(let item):
            item.gameDetails.id.uuidString
        case .kiwi(let item):
            item.gameDetails.id.uuidString
        case .lychee(let item):
            item.gameDetails.id.uuidString
        case .mandarine(let item):
            item.gameDetails.id.uuidString
        case .mango(let item):
            item.gameDetails.id.uuidString
        case .plum(let item):
            item.gameDetails.id.uuidString
        case .soursop(let item):
            item.gameDetails.id.uuidString
        case .strawberry(let item):
            item.gameDetails.id.uuidString
        case .tomato(let item):
            item.gameDetails.id.uuidString
        }
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: borrowing LibraryItem, rhs: borrowing LibraryItem) -> Bool {
        lhs.id == rhs.id
    }
    
    case apricot(ApricotItem)
    case banana(BananaItem)
    case cherry(CherryItem)
    case cytrus(CytrusItem)
    case durian(DurianItem)
    case fig(FigItem)
    case grape(GrapeItem)
    case guava(GuavaItem)
    case kiwi(KiwiItem)
    case lychee(LycheeItem)
    case mandarine(MandarineItem)
    case mango(MangoItem)
    case plum(PlumItem)
    case soursop(SoursopItem)
    case strawberry(StrawberryItem)
    case tomato(TomatoItem)
}
