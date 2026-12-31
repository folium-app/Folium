//
//  GamesController.swift
//  Folium
//
//  Created by Jarrod Norwell on 3/6/2026.
//

import ColourKit
import ExtensionsKit
import FontKit
import MultipeerConnectivity
import OnboardingKit
import StoreKit
import SwiftUI
import UniformTypeIdentifiers
import UIKit

@preconcurrency import RPCS3Kit
import VionBridge

enum FileImportType {
    case game, system(SystemFile), none
}

enum HostingOrJoiningState {
    case disconnected,
         hosting,
         joined
}

typealias DataSource = UICollectionViewDiffableDataSource<String, LibraryItem>
typealias Snapshot = NSDiffableDataSourceSnapshot<String, LibraryItem>

class GamesController : UICollectionViewController {
    var fileImportType: FileImportType = .none
    
    var hostingOrJoiningState: HostingOrJoiningState = .disconnected
    var selectedSnapshot: SelectedSnapshot = .durian {
        didSet {
            guard let dataSource else {
                return
            }
            
            if #available(iOS 26.0, *) {
                navigationItem.largeSubtitle = selectedSnapshot.system?.console ?? selectedSnapshot.string
                navigationItem.subtitle = navigationItem.largeSubtitle
            }
            
            Task {
                switch selectedSnapshot {
                case .apricot:
                    guard let apricotSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(apricotSnapshot)
                case .banana:
                    guard let bananaSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(bananaSnapshot)
                case .cherry:
                    guard let cherrySnapshot else {
                        return
                    }
                    
                    await dataSource.apply(cherrySnapshot)
                case .cytrus:
                    guard let cytrusSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(cytrusSnapshot)
                case .durian:
                    guard let durianSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(durianSnapshot)
                case .fig:
                    guard let figSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(figSnapshot)
                case .grape:
                    guard let grapeSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(grapeSnapshot)
                case .guava:
                    guard let guavaSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(guavaSnapshot)
                case .kiwi:
                    guard let kiwiSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(kiwiSnapshot)
                case .lychee:
                    guard let lycheeSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(lycheeSnapshot)
                case .mandarine:
                    guard let mandarineSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(mandarineSnapshot)
                case .mango:
                    guard let mangoSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(mangoSnapshot)
                case .plum:
                    guard let plumSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(plumSnapshot)
                case .soursop:
                    guard let soursopSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(soursopSnapshot)
                case .strawberry:
                    guard let strawberrySnapshot else {
                        return
                    }
                    
                    await dataSource.apply(strawberrySnapshot)
                case .tomato:
                    guard let tomatoSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(tomatoSnapshot)
                default:
                    break
                }
            }
        }
    }
    
    var dataSource: DataSource?
    var apricotSnapshot: Snapshot?
    var bananaSnapshot: Snapshot?
    var cherrySnapshot: Snapshot?
    var cytrusSnapshot: Snapshot?
    var durianSnapshot: Snapshot?
    var figSnapshot: Snapshot?
    var grapeSnapshot: Snapshot?
    var guavaSnapshot: Snapshot?
    var kiwiSnapshot: Snapshot?
    var lycheeSnapshot: Snapshot?
    var mandarineSnapshot: Snapshot?
    var mangoSnapshot: Snapshot?
    var plumSnapshot: Snapshot?
    var soursopSnapshot: Snapshot?
    var strawberrySnapshot: Snapshot?
    var tomatoSnapshot: Snapshot?
    
    nonisolated(unsafe) var advertiser: MCNearbyServiceAdvertiser? = nil
    nonisolated(unsafe) var browser: MCNearbyServiceBrowser? = nil
    nonisolated(unsafe) var session: MCSession? = nil
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if let navigationController {
            navigationController.navigationBar.prefersLargeTitles = true
        }
        
        if #available(iOS 26.0, *) {
            navigationItem.largeTitle = "Games"
            navigationItem.title = navigationItem.largeTitle
        } else {
            navigationItem.title = "Games"
        }
        
        navigationItem.trailingItemGroups = [
            UIBarButtonItemGroup(barButtonItems: [
                UIBarButtonItem(image: UIImage(systemName: "plus"),
                                primaryAction: UIAction(image: UIImage(systemName: "opticaldisc")) { action in
                                    self.fileImportType = .game
                                    
                                    let documentPickerController = UIDocumentPickerViewController(forOpeningContentTypes: self.selectedSnapshot.types, asCopy: true)
                                    documentPickerController.delegate = self
                                    self.present(documentPickerController, animated: true)
                                }),
                UIBarButtonItem(image: UIImage(systemName: "ellipsis"), menu: UIMenu(children: [
                    UIDeferredMenuElement.uncached { completion in
                        let result = UserDefaults.standard.bool(forKey: "extraFeaturesPurchased")
                        
                        completion([
                            UIMenu(options: .displayInline, children: [
                                UIMenu(title: "Bandai", image: UIImage(systemName: "cpu"), children: [
                                    UIAction(title: "WonderSwan", subtitle: "+ WonderSwan Color") { action in
                                        self.selectedSnapshot = .durian
                                    }
                                ]),
                                UIMenu(title: "Coleco", image: UIImage(systemName: "cpu"), children: [
                                    UIAction(title: "ColecoVision") { action in
                                        self.selectedSnapshot = .cherry
                                    }
                                ]),
                                UIMenu(title: "Nintendo", image: UIImage(systemName: "cpu"), children: [
                                    UIAction(title: "3DS", subtitle: "+ New 3DS") { action in
                                        self.selectedSnapshot = .cytrus
                                    },
                                    UIAction(title: "DS", subtitle: "+ DSi") { action in
                                        self.selectedSnapshot = .grape
                                    },
                                    UIAction(title: "Game Boy", subtitle: "+ Game Boy Color") { action in
                                        self.selectedSnapshot = .kiwi
                                    },
                                    UIAction(title: "Game Boy Advance") { action in
                                        self.selectedSnapshot = .tomato
                                    },
                                    UIAction(title: "Nintendo Entertainment System") { action in
                                        self.selectedSnapshot = .mango
                                    },
                                    UIMenu(options: .displayInline, preferredElementSize: .automatic, children: [
                                        UIDeferredMenuElement.uncached { completion in
                                            completion([
                                                UIAction(title: "Nintendo Switch", subtitle: result ? "Experimental" : "Extra Feature", image: result ? UIImage(systemName: "ladybug") : UIImage(systemName: "bag"), attributes: result ? [] : .disabled) { action in
                                                    self.selectedSnapshot = .strawberry
                                                },
                                                UIAction(title: "Nintendo Wii-U", subtitle: result ? "Experimental" : "Extra Feature", image: result ? UIImage(systemName: "ladybug") : UIImage(systemName: "bag"), attributes: result ? [] : .disabled) { action in
                                                    self.selectedSnapshot = .apricot
                                                }
                                            ])
                                        }
                                    ]),
                                    UIAction(title: "Super Nintendo Entertainment System") { action in
                                        self.selectedSnapshot = .lychee
                                    }
                                ]),
                                UIAction(title: "PC Engine", image: UIImage(systemName: "cpu")) { action in
                                    self.selectedSnapshot = .guava
                                },
                                UIMenu(title: "SEGA", image: UIImage(systemName: "cpu"), children: [
                                    UIAction(title: "Genesis", subtitle: "+ Mega Drive") { action in
                                        self.selectedSnapshot = .plum
                                    }
                                ]),
                                UIMenu(title: "Sony", image: UIImage(systemName: "cpu"), children: [
                                    UIAction(title: "PlayStation 1") { action in
                                        self.selectedSnapshot = .mandarine
                                    },
                                    UIMenu(options: .displayInline, preferredElementSize: .automatic, children: [
                                        UIDeferredMenuElement.uncached { completion in
                                            completion([
                                                UIAction(title: "PlayStation 3", subtitle: result ? "Experimental" : "Extra Feature", image: result ? UIImage(systemName: "ladybug") : UIImage(systemName: "bag"), attributes: result ? [] : .disabled) { action in
                                                    self.selectedSnapshot = .soursop
                                                }
                                            ])
                                        }
                                    ]),
                                    UIAction(title: "PlayStation Portable") { action in
                                        self.selectedSnapshot = .banana
                                    },
                                    UIAction(title: "PlayStation Vita") { action in
                                        self.selectedSnapshot = .fig
                                    }
                                ])
                            ]),
                            UIAction(title: self.selectedSnapshot.string, subtitle: "Open in Files", image: UIImage(systemName: "arrow.up.forward.app")) { action in
                                if let documentDirectoryURL: URL = .documentDirectoryURL, let sharedDocumentsURL: URL = URL(string: "shareddocuments://\(documentDirectoryURL.path)") {
                                    let url: URL = sharedDocumentsURL.appending(component: self.selectedSnapshot.string)
                                    Task {
                                        await UIApplication.shared.open(url)
                                    }
                                }
                            }
                        ])
                    }
                ]))
            ], representativeItem: nil),
            UIBarButtonItemGroup(barButtonItems: [
                UIBarButtonItem(image: UIImage(systemName: "network"), menu: UIMenu(children: [
                    UIDeferredMenuElement.uncached { completion in
                        guard let advertiser: MCNearbyServiceAdvertiser = self.advertiser,
                              let browser: MCNearbyServiceBrowser = self.browser,
                              let session: MCSession = self.session else {
                            completion([])
                            return
                        }
                        
                        let leaveAction: UIAction = UIAction(title: "Leave",
                                                             image: UIImage(systemName: "network.slash"),
                                                             attributes: .destructive) { handler in
                            self.hostingOrJoiningState = .disconnected
                            advertiser.stopAdvertisingPeer()
                            browser.stopBrowsingForPeers()
                        }
                        
                        let hostAction: UIAction = UIAction(title: self.hostingOrJoiningState == .hosting ? "Hosting" : "Host",
                                                            image: UIImage(systemName: "wave.3.up"),
                                                            attributes: self.hostingOrJoiningState == .hosting ? .disabled : []) { handler in
                            self.hostingOrJoiningState = .hosting
                            advertiser.startAdvertisingPeer()
                        }
                        
                        let joinAction: UIAction = UIAction(title: self.hostingOrJoiningState == .joined ? "Joined" : "Join",
                                                            image: UIImage(systemName: "wave.3.down"),
                                                            attributes: self.hostingOrJoiningState == .joined ? .disabled : []) { handler in
                            self.hostingOrJoiningState = .joined
                            browser.startBrowsingForPeers()
                        }
                        
                        var children: [UIMenuElement] = []
                        
                        switch self.hostingOrJoiningState {
                        case .disconnected:
                            children = [hostAction, joinAction]
                        case .hosting:
                            children = [hostAction]
                        case .joined:
                            children = [joinAction]
                        }
                        
                        if self.hostingOrJoiningState != .disconnected && session.connectedPeers.count > 0 {
                            children.append(leaveAction)
                        }
                        
                        if UserDefaults.standard.bool(forKey: "extraFeaturesPurchased") {
                            completion([UIMenu(options: .displayInline, preferredElementSize: .medium, children: children)])
                        } else {
                            completion([
                                UIAction(title: "P2P Multiplayer", subtitle: "Extra Feature", image: UIImage(systemName: "bag")) { action in
                                    if let tabController: TabController = self.tabBarController as? TabController {
                                        tabController.switchSettingsSnapshot(for: .application)
                                        tabController.selectedIndex = .settingsController
                                    }
                                }
                            ])
                        }
                    }
                ]))
            ], representativeItem: nil)
        ]
        navigationItem.style = .browser
        view.backgroundColor = .systemBackground
        
        if #available(iOS 26.0, *) {
            collectionView.bottomEdgeEffect.style = .soft
            collectionView.topEdgeEffect.style = .soft
        }
        
        let refreshControl: UIRefreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(repopulate(_:)), for: .valueChanged)
        collectionView.refreshControl = refreshControl
        
        let apricotCell = CellManager.Library.genericCell(viewController: self)
        let bananaCell = CellManager.Library.genericCell(viewController: self)
        let cherryCell = CellManager.Library.genericCell(viewController: self)
        let cytrusCell = CellManager.Library.genericCell(viewController: self)
        let durianCell = CellManager.Library.genericCell(viewController: self)
        let figCell = CellManager.Library.genericCell(viewController: self)
        let grapeCell = CellManager.Library.genericCell(viewController: self)
        let guavaCell = CellManager.Library.genericCell(viewController: self)
        let kiwiCell = CellManager.Library.genericCell(viewController: self)
        let lycheeCell = CellManager.Library.genericCell(viewController: self)
        let mandarineCell = CellManager.Library.genericCell(viewController: self)
        let mangoCell = CellManager.Library.genericCell(viewController: self)
        let plumCell = CellManager.Library.genericCell(viewController: self)
        let soursopCell = CellManager.Library.genericCell(viewController: self)
        let strawberryCell = CellManager.Library.genericCell(viewController: self)
        let tomatoCell = CellManager.Library.genericCell(viewController: self)
        
        let supplementaryCell: UICollectionView.SupplementaryRegistration<UICollectionViewListCell> = UICollectionView.SupplementaryRegistration(elementKind: .header) { supplementaryView, elementKind, indexPath in
            var contentConfiguration = UIListContentConfiguration.extraProminentInsetGroupedHeader()
            if let dataSource = self.dataSource, let system = dataSource.sectionIdentifier(for: indexPath.section) {
                contentConfiguration.text = system
            }
            supplementaryView.contentConfiguration = contentConfiguration
        }
        
        dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, itemIdentifier in
            switch itemIdentifier {
            case .apricot(let item):
                collectionView.dequeueConfiguredReusableCell(using: apricotCell, for: indexPath, item: .apricot(item))
            case .banana(let item):
                collectionView.dequeueConfiguredReusableCell(using: bananaCell, for: indexPath, item: .banana(item))
            case .cherry(let item):
                collectionView.dequeueConfiguredReusableCell(using: cherryCell, for: indexPath, item: .cherry(item))
            case .cytrus(let item):
                collectionView.dequeueConfiguredReusableCell(using: cytrusCell, for: indexPath, item: .cytrus(item))
            case .durian(let item):
                collectionView.dequeueConfiguredReusableCell(using: durianCell, for: indexPath, item: .durian(item))
            case .fig(let item):
                collectionView.dequeueConfiguredReusableCell(using: figCell, for: indexPath, item: .fig(item))
            case .grape(let item):
                collectionView.dequeueConfiguredReusableCell(using: grapeCell, for: indexPath, item: .grape(item))
            case .guava(let item):
                collectionView.dequeueConfiguredReusableCell(using: guavaCell, for: indexPath, item: .guava(item))
            case .kiwi(let item):
                collectionView.dequeueConfiguredReusableCell(using: kiwiCell, for: indexPath, item: .kiwi(item))
            case .lychee(let item):
                collectionView.dequeueConfiguredReusableCell(using: lycheeCell, for: indexPath, item: .lychee(item))
            case .mandarine(let item):
                collectionView.dequeueConfiguredReusableCell(using: mandarineCell, for: indexPath, item: .mandarine(item))
            case .mango(let item):
                collectionView.dequeueConfiguredReusableCell(using: mangoCell, for: indexPath, item: .mango(item))
            case .plum(let item):
                collectionView.dequeueConfiguredReusableCell(using: plumCell, for: indexPath, item: .plum(item))
            case .soursop(let item):
                collectionView.dequeueConfiguredReusableCell(using: soursopCell, for: indexPath, item: .soursop(item))
            case .strawberry(let item):
                collectionView.dequeueConfiguredReusableCell(using: strawberryCell, for: indexPath, item: .strawberry(item))
            case .tomato(let item):
                collectionView.dequeueConfiguredReusableCell(using: tomatoCell, for: indexPath, item: .tomato(item))
            }
        }
        
        guard let dataSource else {
            return
        }
        
        dataSource.supplementaryViewProvider = { collectionView, elementKind, indexPath in
            collectionView.dequeueConfiguredReusableSupplementary(using: supplementaryCell, for: indexPath)
        }
        
        if let ss = SelectedSnapshot.from(integer: UserDefaults.standard.integer(forKey: "folium.defaultSystemForLibrary")) {
            selectedSnapshot = ss
        }
        
        if !UserDefaults.standard.bool(forKey: "folium.2.6.16.whatsNewComplete") {
            let whatsNewController = WhatsNewController()
            whatsNewController.modalPresentationStyle = .fullScreen
            present(whatsNewController, animated: true)
        }
        
        Task {
            await populateGames()
        }
        
        let peerID: MCPeerID = MCPeerID(displayName: UIDevice.current.name)
        advertiser = MCNearbyServiceAdvertiser(peer: peerID, discoveryInfo: nil, serviceType: "foliumlink")
        browser = MCNearbyServiceBrowser(peer: peerID, serviceType: "foliumlink")
        session = MCSession(peer: peerID, securityIdentity: nil, encryptionPreference: .none)
        
        if let advertiser: MCNearbyServiceAdvertiser, let browser: MCNearbyServiceBrowser, let session: MCSession {
            advertiser.delegate = self
            browser.delegate = self
            session.delegate = self
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if #available(iOS 18.0, *), let tabBarController {
            tabBarController.setTabBarHidden(false, animated: true)
        }
    }
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let tabController: TabController = tabBarController as? TabController,
              tabController.item == nil,
              let dataSource,
              let item = dataSource.itemIdentifier(for: indexPath) else {
            return
        }
        
        func beginImporting(systemFile: SystemFile) {
            fileImportType = .system(systemFile)
            
            let documentPickerController = UIDocumentPickerViewController(forOpeningContentTypes: [
                .item
            ], asCopy: true)
            documentPickerController.delegate = self
            present(documentPickerController, animated: true)
        }
        
        func requiresSystemFiles(for system: System) async -> (Bool, [SystemFile]) {
            let systemFiles: [SystemFile] = await tabController.directoryManager.unavailableSystemFiles
            return (systemFiles.contains(where: { systemFile in systemFile.system == system }), systemFiles.filter { systemFile in systemFile.system == system })
        }
        
        let alertController: UIAlertController = UIAlertController(title: "Requires System Files",
                                                                   message: "Required system files for this console cannot be found, please tap one of the options below to import them",
                                                                   preferredStyle: .alert)
        
        Task {
            switch item {
            case .apricot(let item):
                let libraryItem = LibraryItem.apricot(item)
                tabController.item = libraryItem
                
                if UserDefaults.standard.integer(forKey: "folium.apricotExperimentalController") == 1 {
                    let controller = GenericEmulationController(libraryItem: libraryItem)
                    tabController.switchEmulationController(with: controller)
                    tabController.switchSettingsSnapshot(for: selectedSnapshot)
                } else {
                    let controller = ApricotController()
                    tabController.switchEmulationController(with: controller)
                    tabController.switchSettingsSnapshot(for: selectedSnapshot)
                }
            case .banana(let item):
                let libraryItem = LibraryItem.banana(item)
                tabController.item = libraryItem
                
                if UserDefaults.standard.integer(forKey: "folium.bananaExperimentalController") == 1 {
                    let controller = GenericEmulationController(libraryItem: libraryItem)
                    tabController.switchEmulationController(with: controller)
                    tabController.switchSettingsSnapshot(for: selectedSnapshot)
                } else {
                    let controller = BananaController()
                    tabController.switchEmulationController(with: controller)
                    tabController.switchSettingsSnapshot(for: selectedSnapshot)
                }
            case .cherry(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    let libraryItem = LibraryItem.cherry(item)
                    tabController.item = libraryItem
                    
                    if UserDefaults.standard.integer(forKey: "folium.cherryExperimentalController") == 1 {
                        let controller = GenericEmulationController(libraryItem: libraryItem)
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                    } else {
                        let controller = CherryController()
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                        
                        let encoder: JSONEncoder = JSONEncoder()
                        do {
                            let packet: P2P.Packet = P2P.Packet(data: Data(), dataType: .prepare(.cherry))
                            if let session: MCSession, session.connectedPeers.count > 0 {
                                try session.send(encoder.encode(packet), toPeers: session.connectedPeers, with: .reliable)
                            }
                        } catch {
                            print(error, error.localizedDescription)
                        }
                    }
                }
            case .cytrus(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    let libraryItem = LibraryItem.cytrus(item)
                    tabController.item = libraryItem
                    
                    if UserDefaults.standard.integer(forKey: "folium.cytrusExperimentalController") == 1 {
                        let controller = GenericEmulationController(libraryItem: libraryItem)
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                    } else {
                        let controller = CytrusController()
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                    }
                }
            case .durian(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    tabController.item = LibraryItem.durian(item)
                    
                    let durianController: DurianController = DurianController()
                    tabController.switchEmulationController(with: durianController)
                    tabController.switchSettingsSnapshot(for: .durian)
                }
            case .fig(let item):
                if fonts_installed() && main_firmware_installed() && preins_installed() {
                    tabController.item = LibraryItem.fig(item)
                    
                    let figController = FigController(titleId: item.applicationEntryDetails.titleIdentifier)
                    tabController.switchEmulationController(with: figController)
                    tabController.switchSettingsSnapshot(for: .fig)
                } else {
                    var actions: [UIAlertAction] = []
                    
                    if !fonts_installed() {
                        actions.append(UIAlertAction(title: "Install Font Package", style: .default) { action in
                            self.alertForFirmwareInstallation()
                        })
                    }
                    
                    if !main_firmware_installed() {
                        actions.append(UIAlertAction(title: "Install Main Firmware Package", style: .default) { action in
                            self.alertForFirmwareInstallation()
                        })
                    }
                    
                    if !preins_installed() {
                        actions.append(UIAlertAction(title: "Install Pre-Install Package", style: .default) { action in
                            self.alertForFirmwareInstallation()
                        })
                    }
                    
                    for action in actions {
                        alertController.addAction(action)
                    }
                    
                    present(alertController, animated: true)
                }
            case .grape(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    tabController.item = LibraryItem.grape(item)
                    
                    let grapeController: GrapeController = GrapeController()
                    tabController.switchEmulationController(with: grapeController)
                    tabController.switchSettingsSnapshot(for: .grape)
                }
            case .guava(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    tabController.item = LibraryItem.guava(item)
                    
                    let guavaController: GuavaController = GuavaController()
                    tabController.switchEmulationController(with: guavaController)
                    tabController.switchSettingsSnapshot(for: .guava)
                }
            case .kiwi(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    tabController.item = LibraryItem.kiwi(item)
                    
                    let kiwiController: KiwiController = KiwiController()
                    tabController.switchEmulationController(with: kiwiController)
                    tabController.switchSettingsSnapshot(for: .kiwi)
                }
            case .lychee(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    tabController.item = LibraryItem.lychee(item)
                    
                    let lycheeController: LycheeController = LycheeController()
                    tabController.switchEmulationController(with: lycheeController)
                    tabController.switchSettingsSnapshot(for: .lychee)
                }
            case .mandarine(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    let libraryItem = LibraryItem.mandarine(item)
                    tabController.item = libraryItem
                    
                    if UserDefaults.standard.integer(forKey: "folium.mandarineExperimentalController") == 1 {
                        let controller = GenericEmulationController(libraryItem: libraryItem)
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                    } else {
                        let controller = MandarineController()
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                        
                        let encoder: JSONEncoder = JSONEncoder()
                        do {
                            let packet: P2P.Packet = P2P.Packet(data: Data(), dataType: .prepare(.mandarine))
                            if let session: MCSession, session.connectedPeers.count > 0 {
                                try session.send(encoder.encode(packet), toPeers: session.connectedPeers, with: .reliable)
                            }
                        } catch {
                            print(error, error.localizedDescription)
                        }
                    }
                }
            case .mango(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    tabController.item = LibraryItem.mango(item)
                    
                    let mangoController: MangoController = MangoController()
                    tabController.switchEmulationController(with: mangoController)
                    tabController.switchSettingsSnapshot(for: .mango)
                }
            case .plum(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    tabController.item = LibraryItem.plum(item)
                    
                    let plumController: PlumController = PlumController()
                    tabController.switchEmulationController(with: plumController)
                    tabController.switchSettingsSnapshot(for: .plum)
                    
                    let encoder: JSONEncoder = JSONEncoder()
                    do {
                        let packet: P2P.Packet = P2P.Packet(data: Data(), dataType: .prepare(.plum))
                        if let session: MCSession, session.connectedPeers.count > 0 {
                            try session.send(encoder.encode(packet), toPeers: session.connectedPeers, with: .reliable)
                        }
                    } catch {
                        print(error, error.localizedDescription)
                    }
                }
            case .soursop(let item):
                tabController.item = LibraryItem.soursop(item)
                
                let soursopController = SoursopController()
                tabController.switchEmulationController(with: soursopController)
                tabController.switchSettingsSnapshot(for: .soursop)
            case .strawberry(let item):
                let alertController = UIAlertController(title: "Warning", message: "Emulation of this system is limited, expect some games to not work and working games to be slow, this system is not perfected yet", preferredStyle: .alert)
                alertController.addAction(UIAlertAction(title: "Play", style: .default) { action in
                    let libraryItem = LibraryItem.strawberry(item)
                    tabController.item = libraryItem
                    
                    if UserDefaults.standard.integer(forKey: "folium.strawberryExperimentalController") == 1 {
                        let controller = GenericEmulationController(libraryItem: libraryItem)
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: self.selectedSnapshot)
                    } else {
                        let controller = StrawberryController()
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: self.selectedSnapshot)
                    }
                })
                alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                alertController.preferredAction = alertController.actions.first
                present(alertController, animated: true)
            case .tomato(let item):
                let (result, systemFiles) = await requiresSystemFiles(for: item.system)
                if result {
                    for systemFile in systemFiles {
                        alertController.addAction(UIAlertAction(title: systemFile.fileName, style: .default) { action in
                            beginImporting(systemFile: systemFile)
                        })
                    }
                    
                    present(alertController, animated: true)
                } else {
                    let libraryItem = LibraryItem.tomato(item)
                    tabController.item = libraryItem
                    
                    if UserDefaults.standard.integer(forKey: "folium.tomatoExperimentalController") == 1 {
                        let controller = GenericEmulationController(libraryItem: libraryItem)
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                    } else {
                        let controller = TomatoController()
                        tabController.switchEmulationController(with: controller)
                        tabController.switchSettingsSnapshot(for: selectedSnapshot)
                    }
                }
            }
        }
    }
    
    func generateSnapshot(for snapshot: inout Snapshot, for items: [LibraryItem]) {
        func identifier(for item: LibraryItem) -> UUID {
            switch item {
            case .apricot(let item):
                item.gameDetails.id
            case .banana(let item):
                item.gameDetails.id
            case .cherry(let item):
                item.gameDetails.id
            case .cytrus(let item):
                item.gameDetails.id
            case .durian(let item):
                item.gameDetails.id
            case .fig(let item):
                item.applicationEntryDetails.id
            case .grape(let item):
                item.gameDetails.id
            case .guava(let item):
                item.gameDetails.id
            case .kiwi(let item):
                item.gameDetails.id
            case .lychee(let item):
                item.gameDetails.id
            case .mandarine(let item):
                item.gameDetails.id
            case .mango(let item):
                item.gameDetails.id
            case .plum(let item):
                item.gameDetails.id
            case .soursop(let item):
                item.gameDetails.id
            case .strawberry(let item):
                item.gameDetails.id
            case .tomato(let item):
                item.gameDetails.id
            }
        }

        func prefix(for item: LibraryItem) -> String {
            switch item {
            case .apricot(let item):
                item.gameDetails.prefix
            case .banana(let item):
                item.gameDetails.prefix
            case .cherry(let item):
                item.gameDetails.prefix
            case .cytrus(let item):
                item.gameDetails.prefix
            case .durian(let item):
                item.gameDetails.prefix
            case .fig(let item):
                item.applicationEntryDetails.prefix
            case .grape(let item):
                item.gameDetails.prefix
            case .guava(let item):
                item.gameDetails.prefix
            case .kiwi(let item):
                item.gameDetails.prefix
            case .lychee(let item):
                item.gameDetails.prefix
            case .mandarine(let item):
                item.gameDetails.prefix
            case .mango(let item):
                item.gameDetails.prefix
            case .plum(let item):
                item.gameDetails.prefix
            case .soursop(let item):
                item.gameDetails.prefix
            case .strawberry(let item):
                item.gameDetails.prefix
            case .tomato(let item):
                item.gameDetails.prefix
            }
        }

        let sections = items
            .mapUniqueBy({ $0 }, key: prefix(for:))
            .map(prefix(for:))
            .uniqued()
            .sorted()

        snapshot.appendSections(sections)

        for section in sections {
            snapshot.appendItems(
                items.filter { prefix(for: $0) == section },
                toSection: section
            )
        }
    }
    
    func populateGames(_ reinitialisingSystem: Bool = false) async {
        if let dataSource, let tabController: TabController = tabBarController as? TabController {
            apricotSnapshot = Snapshot()
            guard var apricotSnapshot else {
                return
            }
            generateSnapshot(for: &apricotSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .apricot))
            self.apricotSnapshot = apricotSnapshot
            
            bananaSnapshot = Snapshot()
            guard var bananaSnapshot else {
                return
            }
            generateSnapshot(for: &bananaSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .banana))
            self.bananaSnapshot = bananaSnapshot
            
            cherrySnapshot = Snapshot()
            guard var cherrySnapshot else {
                return
            }
            generateSnapshot(for: &cherrySnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .cherry))
            self.cherrySnapshot = cherrySnapshot
            
            cytrusSnapshot = Snapshot()
            guard var cytrusSnapshot else {
                return
            }
            generateSnapshot(for: &cytrusSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .cytrus))
            self.cytrusSnapshot = cytrusSnapshot
            
            durianSnapshot = Snapshot()
            guard var durianSnapshot else {
                return
            }
            generateSnapshot(for: &durianSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .durian))
            self.durianSnapshot = durianSnapshot
            
            figSnapshot = Snapshot()
            guard var figSnapshot else {
                return
            }
            generateSnapshot(for: &figSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .fig))
            self.figSnapshot = figSnapshot
            
            grapeSnapshot = Snapshot()
            guard var grapeSnapshot else {
                return
            }
            generateSnapshot(for: &grapeSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .grape))
            self.grapeSnapshot = grapeSnapshot
            
            guavaSnapshot = Snapshot()
            guard var guavaSnapshot else {
                return
            }
            generateSnapshot(for: &guavaSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .guava))
            self.guavaSnapshot = guavaSnapshot
            
            kiwiSnapshot = Snapshot()
            guard var kiwiSnapshot else {
                return
            }
            generateSnapshot(for: &kiwiSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .kiwi))
            self.kiwiSnapshot = kiwiSnapshot
            
            lycheeSnapshot = Snapshot()
            guard var lycheeSnapshot else {
                return
            }
            generateSnapshot(for: &lycheeSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .lychee))
            self.lycheeSnapshot = lycheeSnapshot
            
            mandarineSnapshot = Snapshot()
            guard var mandarineSnapshot else {
                return
            }
            generateSnapshot(for: &mandarineSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .mandarine))
            self.mandarineSnapshot = mandarineSnapshot
            
            mangoSnapshot = Snapshot()
            guard var mangoSnapshot else {
                return
            }
            generateSnapshot(for: &mangoSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .mango))
            self.mangoSnapshot = mangoSnapshot
            
            plumSnapshot = Snapshot()
            guard var plumSnapshot else {
                return
            }
            generateSnapshot(for: &plumSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .plum))
            self.plumSnapshot = plumSnapshot
            
            soursopSnapshot = Snapshot()
            guard var soursopSnapshot else {
                return
            }
            generateSnapshot(for: &soursopSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .soursop))
            self.soursopSnapshot = soursopSnapshot
            
            strawberrySnapshot = Snapshot()
            guard var strawberrySnapshot else {
                return
            }
            generateSnapshot(for: &strawberrySnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .strawberry))
            self.strawberrySnapshot = strawberrySnapshot
            
            tomatoSnapshot = Snapshot()
            guard var tomatoSnapshot else {
                return
            }
            generateSnapshot(for: &tomatoSnapshot, for: await tabController.gamePopulationManager.retrieveGames(for: .tomato))
            self.tomatoSnapshot = tomatoSnapshot
            
            
            Task {
                if #available(iOS 26.0, *) {
                    navigationItem.largeSubtitle = selectedSnapshot.system?.console ?? selectedSnapshot.string
                    navigationItem.subtitle = navigationItem.largeSubtitle
                }
                
                switch selectedSnapshot {
                case .apricot:
                    await dataSource.apply(apricotSnapshot)
                case .banana:
                    await dataSource.apply(bananaSnapshot)
                case .cherry:
                    await dataSource.apply(cherrySnapshot)
                case .cytrus:
                    await dataSource.apply(cytrusSnapshot)
                case .durian:
                    await dataSource.apply(durianSnapshot)
                case .fig:
                    await dataSource.apply(figSnapshot)
                case .grape:
                    await dataSource.apply(grapeSnapshot)
                case .guava:
                    await dataSource.apply(guavaSnapshot)
                case .kiwi:
                    await dataSource.apply(kiwiSnapshot)
                case .lychee:
                    await dataSource.apply(lycheeSnapshot)
                case .mandarine:
                    await dataSource.apply(mandarineSnapshot)
                case .mango:
                    await dataSource.apply(mangoSnapshot)
                case .plum:
                    await dataSource.apply(plumSnapshot)
                case .soursop:
                    await dataSource.apply(soursopSnapshot)
                case .strawberry:
                    await dataSource.apply(strawberrySnapshot)
                case .tomato:
                    await dataSource.apply(tomatoSnapshot)
                default:
                    break
                }
            }
        }
    }
    
    @objc func repopulate(_ refreshControl: UIRefreshControl) {
        Task {
            refreshControl.beginRefreshing()
            await populateGames()
            refreshControl.endRefreshing()
        }
    }
    
    func openDocumentPickerForInstall() {
        let documentPickerController = UIDocumentPickerViewController(forOpeningContentTypes: [
            .item
        ], asCopy: true)
        documentPickerController.delegate = self
        present(documentPickerController, animated: true)
    }
}

extension GamesController : UIDocumentPickerDelegate, UINavigationControllerDelegate {
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        controller.dismiss(animated: true)
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        if let system = selectedSnapshot.system, system == .fig {
            if let url = urls.first {
                switch url.lowercasedPathExtension {
                case "pkg":
                    installPackagePKGs(urls)
                case "pup":
                    installFirmwarePUP(url)
                case "vpk", "zip":
                    installPackageZIPVPKs(urls)
                case "bin":
                    installBINRIFs(urls)
                case "rap":
                    installRAP(url)
                default:
                    break
                }
            }
        } else if let system = selectedSnapshot.system, system == .soursop {
            if let url = urls.first {
                switch url.lowercasedPathExtension {
                case "pkg":
                    _ = Task {
                        do {
                            try await RPCS3Emulator.shared.installPackage(at: url, progress: { progress in
                                print(progress)
                            })
                            await self.populateGames()
                        } catch {
                            print(#file, #function, #line, error, error.localizedDescription)
                        }
                    }
                case "pup":
                    _ = Task {
                        try await RPCS3Emulator.shared.installFirmware(at: url, progress: { progress in
                            print(progress)
                        })
                        await self.populateGames()
                    }
                case "rap":
                    installRAP(url)
                default:
                    break
                }
            }
        } else {
            var systemDirectoryURL = URL.documentsDirectory
            switch selectedSnapshot {
            case .application:
                break
            case .apricot,
                    .banana,
                    .cherry,
                    .cytrus,
                    .durian,
                    .grape,
                    .guava,
                    .kiwi,
                    .lychee,
                    .mandarine,
                    .mango,
                    .plum,
                    .soursop,
                    .strawberry,
                    .tomato:
                systemDirectoryURL.append(component: selectedSnapshot.string)
            case .fig:
                break
            }
            
            switch fileImportType {
            case .game:
                systemDirectoryURL.append(component: "games")
            case .system(let systemFile):
                systemDirectoryURL.append(component: systemFile.path)
            case .none:
                systemDirectoryURL.append(component: "system_data")
            }
            
            Task {
                await urls.asyncForEach { url in
                    do {
                        try FileManager.default.copyItem(at: url,
                                                         to: systemDirectoryURL.appending(component: url.lastPathComponent))
                        
                        if case .system(let systemFile) = self.fileImportType, let tabController: TabController = tabBarController as? TabController {
                            await tabController.directoryManager.removeUnavailableSystemFile(systemFile.fileName)
                        }
                        
                        self.fileImportType = .none
                    } catch {
                        print(error, error.localizedDescription)
                    }
                }
                
                controller.dismiss(animated: true) {
                    Task {
                        await self.populateGames()
                    }
                }
            }
        }
    }
}

extension GamesController : MCNearbyServiceAdvertiserDelegate {
    nonisolated func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID,
                                withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        if let session: MCSession {
            invitationHandler(true, session)
        }
    }
}

extension GamesController : MCNearbyServiceBrowserDelegate {
    nonisolated func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        if let session: MCSession {
            browser.invitePeer(peerID, to: session, withContext: nil, timeout: 30.0)
        }
    }
    
    nonisolated func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        Task { @MainActor in
            hostingOrJoiningState = .disconnected
            
            let barButtonItem: UIBarButtonItem? = self.navigationItem.trailingItemGroups.last?.barButtonItems.first
            if let barButtonItem: UIBarButtonItem {
                barButtonItem.tintColor = if hostingOrJoiningState == .disconnected {
                    nil
                } else {
                    .tintColor
                }
            }
        }
    }
}

extension GamesController : MCSessionDelegate {
    nonisolated func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        // MCSession/MCPeerID are thread-safe but not marked Sendable
        nonisolated(unsafe) let session: MCSession = session
        nonisolated(unsafe) let peerID: MCPeerID = peerID

        Task { @MainActor in
            switch state {
            case .notConnected:
                hostingOrJoiningState = .disconnected
            default:
                break
            }
            
            let barButtonItem: UIBarButtonItem? = self.navigationItem.trailingItemGroups.last?.barButtonItems.first
            if let barButtonItem: UIBarButtonItem {
                barButtonItem.tintColor = if hostingOrJoiningState == .disconnected {
                    nil
                } else {
                    .tintColor
                }
            }

            // Forward to the active emulation controller; the tab lookup must happen on the main actor
            if let tabController: TabController = tabBarController as? TabController {
                if #available(iOS 18.0, *) {
                    if let emulationController: ScreensController = tabController.tabs[.emulationController].viewController as? ScreensController {
                        emulationController.session(session, peer: peerID, didChange: state)
                    }
                }
            }
        }
    }
    
    nonisolated func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        let decoder: JSONDecoder = JSONDecoder()
        do {
            let packet: P2P.Packet = try decoder.decode(P2P.Packet.self, from: data)
            switch packet.dataType {
            case .prepare(.cherry):
                Task { @MainActor in
                    let cherryController: CherryMPController = CherryMPController()
                    cherryController.system = .cherry
                    if let tabController: TabController = tabBarController as? TabController {
                        tabController.switchEmulationController(with: cherryController)
                    }
                }
            case .prepare(.plum):
                Task { @MainActor in
                    let plumController: PlumMPController = PlumMPController()
                    plumController.system = .plum
                    if let tabController: TabController = tabBarController as? TabController {
                        tabController.switchEmulationController(with: plumController)
                    }
                }
            case .prepare(.mandarine):
                Task { @MainActor in
                    let mandarineController: MandarineMPController = MandarineMPController()
                    mandarineController.system = .mandarine
                    if let tabController: TabController = tabBarController as? TabController {
                        tabController.switchEmulationController(with: mandarineController)
                    }
                }
            default:
                break
            }
        } catch {
            print(error, error.localizedDescription)
        }

        // Forward to the active emulation controller; the tab lookup must happen on the main actor.
        // MCSession/MCPeerID are thread-safe but not marked Sendable
        nonisolated(unsafe) let session: MCSession = session
        nonisolated(unsafe) let peerID: MCPeerID = peerID

        Task { @MainActor in
            if let tabController: TabController = tabBarController as? TabController {
                if #available(iOS 18.0, *) {
                    if let emulationController: ScreensController = tabController.tabs[.emulationController].viewController as? ScreensController {
                        emulationController.session(session, didReceive: data, fromPeer: peerID)
                    }
                }
            }
        }
    }
    
    nonisolated func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String,
                             fromPeer peerID: MCPeerID) {
        
    }
    
    nonisolated func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String,
                             fromPeer peerID: MCPeerID, with progress: Progress) {
        
    }
    
    nonisolated func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String,
                             fromPeer peerID: MCPeerID, at localURL: URL?, withError error: (any Error)?) {
        
    }
}



// MARK: PKG Install
extension GamesController {
    func alertForPKGInstallation() {
        let alertController: UIAlertController = UIAlertController(title: "Install Package",
                                                                   message: "Select a PKG package file to install its associated package",
                                                                   preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: "Select File", style: .default) { action in
            self.installPackageFromPKG()
        })
        
        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        
        alertController.preferredAction = alertController.actions.first
        present(alertController, animated: true)
    }
    
    func installPackageFromPKG() {
        openDocumentPickerForInstall()
    }
    
    // TODO: clean this up... wow it's bad
    func installPackagePKGs(_ urls: [URL]) {
        Thread.detachNewThread {
            for url in urls {
                let packageHeader: PackageHeader = get_package_header(std.string(url.path), Unmanaged.passUnretained(self).toOpaque())
                zrif_exists(std.string(url.path), packageHeader, { path, zrif, exists, context in
                    guard let context else {
                        return
                    }
                    
                    let gamesController: GamesController = Unmanaged<GamesController>.fromOpaque(context).takeUnretainedValue()
                    
                    if exists {
                        install_package_with_zrif(path, zrif, { progress, result, context in
                            if let context, progress >= 100 {
                                let gamesController: GamesController = Unmanaged<GamesController>.fromOpaque(context).takeUnretainedValue()
                                
                                Task { @MainActor in
                                    let alertController: UIAlertController = UIAlertController(title: "Install Successful",
                                                                                               message: "Successfully installed \(String(get_package_title()))",
                                                                                               preferredStyle: .alert)
                                    alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel) { action in
                                        Task { @MainActor in
                                            await gamesController.populateGames()
                                        }
                                    })
                                    alertController.preferredAction = alertController.actions.last
                                    gamesController.present(alertController, animated: true)
                                }
                            }
                        }, Unmanaged.passUnretained(gamesController).toOpaque())
                    } else {
                        // TODO: request user
                    }
                }, Unmanaged.passUnretained(self).toOpaque())
            }
        }
    }
}

// MARK: ZIP/VPK Install
extension GamesController {
    func alertForZIPVPKInstallation() {
        let alertController: UIAlertController = UIAlertController(title: "Install Package",
                                                                   message: "Select a ZIP/VPK package file to install its associated package",
                                                                   preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: "Select File", style: .default) { action in
            self.installPackageFromZIPVPK()
        })
        
        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        
        alertController.preferredAction = alertController.actions.first
        present(alertController, animated: true)
    }
    
    func installPackageFromZIPVPK() {
        openDocumentPickerForInstall()
    }
    
    // TODO: clean this up... wow it's bad
    func installPackageZIPVPKs(_ urls: [URL]) {
        Thread.detachNewThread {
            for url in urls {
                install_archive(std.string(url.path), { progress, result, context in
                    if let context, progress >= 100 {
                        let gamesController: GamesController = Unmanaged<GamesController>.fromOpaque(context).takeUnretainedValue()
                        
                        Task { @MainActor in
                            let alertController: UIAlertController = UIAlertController(title: "Install Successful",
                                                                                       message: "Successfully installed \(String(get_package_title()))",
                                                                                       preferredStyle: .alert)
                            alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel) { action in
                                Task { @MainActor in
                                    await gamesController.populateGames()
                                }
                            })
                            alertController.preferredAction = alertController.actions.last
                            gamesController.present(alertController, animated: true)
                        }
                    }
                }, Unmanaged.passUnretained(self).toOpaque())
            }
        }
    }
}

// MARK: Firmware Install
extension GamesController {
    func alertForFirmwareInstallation() {
        let alertController: UIAlertController = UIAlertController(title: "Install Firmware",
                                                                   message: "Select a PUP firmware file to install its associated firmware",
                                                                   preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: "Select File", style: .default) { action in
            self.installFirmwareFromPUP()
        })
        
        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        
        alertController.preferredAction = alertController.actions.first
        present(alertController, animated: true)
    }
    
    func installFirmwareFromPUP() {
        openDocumentPickerForInstall()
    }
    
    func installFirmwarePUP(_ url: URL? = nil) {
        guard let url: URL else {
            return
        }
        
        let alertController: UIAlertController = UIAlertController(title: "Installing Firmware", message: "0%", preferredStyle: .alert)
        present(alertController, animated: true)
        
        Thread.detachNewThread {
            let firmwareVersion: std.string = install_firmware(std.string(url.path), { progress, context in
                guard let context else {
                    return
                }
                
                let alertController: UIAlertController = Unmanaged.fromOpaque(context).takeUnretainedValue()
                
                DispatchQueue.main.async {
                    alertController.message = "Installation Progress: \(progress)%"
                }
            }, Unmanaged.passUnretained(alertController).toOpaque())
            
            DispatchQueue.main.async {
                alertController.title = "Install Successful"
                alertController.message = "Successfully installed firmware file"
                
                alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
            }
        }
    }
}

// MARK: License Install
extension GamesController {
    func alertForLicenseInstallation() {
        let alertController: UIAlertController = UIAlertController(title: "Install License",
                                                                   message: "Select a BIN or RIF license file to allow for the associated game to be installed",
                                                                   preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: "Select File", style: .default) { action in
            self.installLicenseFromBINRIF()
        })
        
        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        
        alertController.preferredAction = alertController.actions.first
        present(alertController, animated: true)
    }
    
    func installLicenseFromBINRIF() {
        openDocumentPickerForInstall()
    }
    
    func installBINRIFs(_ urls: [URL]) {
        for url in urls {
            var title: String = "Install Successful"
            var message: String = "Successfully installed license file"
            
            if !install_license(std.string(url.path)) {
                title = "Install Unsuccessful"
                message = "Failed to install license file\n\nCheck the log file for more information"
            }
            
            let alertController: UIAlertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
            present(alertController, animated: true)
        }
    }
}

// MARK: RAP Install
extension GamesController {
    func alertForRAPInstallation() {
        let alertController: UIAlertController = UIAlertController(title: "Install License",
                                                                   message: "Select a RAP license file to allow for the associated game to be installed",
                                                                   preferredStyle: .alert)
        
        alertController.addAction(UIAlertAction(title: "Select File", style: .default) { action in
            self.installLicenseFromRAP()
        })
        
        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        
        alertController.preferredAction = alertController.actions.first
        present(alertController, animated: true)
    }
    
    func installLicenseFromRAP() {
        openDocumentPickerForInstall()
    }
    
    func installRAP(_ url: URL) {
        do {
            try installLicense(from: url)
        } catch {
            print(#file, #function, #line, error, error.localizedDescription)
        }
    }
    
    private func installLicense(from url: URL) throws {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }

        let exdata = URL.documentsDirectory
            .appending(path: "Soursop/rpcs3/dev_hdd0/home/00000001/exdata")
        try FileManager.default.createDirectory(at: exdata, withIntermediateDirectories: true)

        // The extension has to be lowercase
        let name = url.deletingPathExtension().lastPathComponent
            + "." + url.pathExtension.lowercased()
        let data = try Data(contentsOf: url)
        try data.write(to: exdata.appending(path: name), options: .atomic)
    }
}
