//
//  SettingsController.swift
//  Folium
//
//  Created by Jarrod Norwell on 3/6/2026.
//

import SettingsKit
import UIKit

import Durian
import Grape
import Mandarine

typealias SettingsDataSource = UICollectionViewDiffableDataSource<SettingSection, SettingsItem>
typealias SettingsSnapshot = NSDiffableDataSourceSnapshot<SettingSection, SettingsItem>

final class SettingsController : UICollectionViewController {
    var dataSource: SettingsDataSource?
    
    var applicationSnapshot, durianSnapshot, grapeSnapshot, mandarineSnapshot: SettingsSnapshot?
    
    var selectedSnapshot: SelectedSnapshot = .application {
        didSet {
            if let dataSource {
                let snapshot: SettingsSnapshot? = switch selectedSnapshot {
                case .application:
                    applicationSnapshot
                case .apricot:
                    nil
                case .banana:
                    nil
                case .cherry:
                    nil
                case .cytrus:
                    nil
                case .durian:
                    durianSnapshot
                case .fig:
                    nil
                case .grape:
                    grapeSnapshot
                case .guava:
                    nil
                case .kiwi:
                    nil
                case .lychee:
                    nil
                case .mandarine:
                    mandarineSnapshot
                case .mango:
                    nil
                case .plum:
                    nil
                case .soursop:
                    nil
                case .strawberry:
                    nil
                case .tomato:
                    nil
                }
                
                if let snapshot {
                    if #available(iOS 26.0, *) {
                        navigationItem.largeSubtitle = selectedSnapshot.system?.console ?? selectedSnapshot.string
                        navigationItem.subtitle = navigationItem.largeSubtitle
                    }
                    
                    Task.detached {
                        await dataSource.apply(snapshot)
                    }
                }
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if let navigationController {
            navigationController.navigationBar.prefersLargeTitles = true
        }
        
        if #available(iOS 26.0, *) {
            navigationItem.largeTitle = "Settings"
            navigationItem.title = navigationItem.largeTitle
        } else {
            navigationItem.title = "Settings"
        }
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), menu: UIMenu(children: [
            UIMenu(options: .displayInline, children: [
                UIAction(title: "Application", image: UIImage(systemName: "app.grid")) { action in
                    self.selectedSnapshot = .application
                }
            ]),
            UIMenu(title: "Bandai", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "WonderSwan", subtitle: "+ WonderSwan Color") { action in
                    self.selectedSnapshot = .durian
                }
            ]),
            UIMenu(title: "Coleco", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "ColecoVision", attributes: .disabled) { action in
                    self.selectedSnapshot = .cherry
                }
            ]),
            UIMenu(title: "Nintendo", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "3DS", subtitle: "+ New 3DS", attributes: .disabled) { action in
                    self.selectedSnapshot = .cytrus
                },
                UIAction(title: "DS", subtitle: "+ DSi") { action in
                    self.selectedSnapshot = .grape
                },
                UIAction(title: "Game Boy", subtitle: "+ Game Boy Color", attributes: .disabled) { action in
                    self.selectedSnapshot = .kiwi
                },
                UIAction(title: "Game Boy Advance", attributes: .disabled) { action in
                    self.selectedSnapshot = .tomato
                },
                UIAction(title: "Nintendo Entertainment System", attributes: .disabled) { action in
                    self.selectedSnapshot = .mango
                },
                UIAction(title: "Nintendo Switch", attributes: .disabled) { action in
                    self.selectedSnapshot = .strawberry
                },
                UIAction(title: "Nintendo Wii", attributes: .disabled) { action in
                    self.selectedSnapshot = .apricot
                },
                UIAction(title: "Super Nintendo Entertainment System", attributes: .disabled) { action in
                    self.selectedSnapshot = .lychee
                }
            ]),
            UIMenu(title: "SEGA", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "Genesis", subtitle: "+ Mega Drive", attributes: .disabled) { action in
                    self.selectedSnapshot = .plum
                }
            ]),
            UIMenu(title: "Sony", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "PlayStation 1") { action in
                    self.selectedSnapshot = .mandarine
                },
                UIAction(title: "PlayStation 3") { action in
                    self.selectedSnapshot = .soursop
                },
                UIAction(title: "PlayStation Portable", attributes: .disabled) { action in
                    self.selectedSnapshot = .banana
                },
                UIAction(title: "PlayStation Vita", attributes: .disabled) { action in
                    self.selectedSnapshot = .fig
                }
            ])
        ]))
        
        navigationItem.style = .browser
        view.backgroundColor = .systemBackground
        
        var configuration: UICollectionLayoutListConfiguration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        configuration.headerMode = .supplementary
        configuration.trailingSwipeActionsConfigurationProvider = { indexPath in
            var actions: [UIContextualAction] = []
            
            if let dataSource = self.dataSource {
                if let item = dataSource.itemIdentifier(for: indexPath) {
                    var title = ""
                    var message: String? = ""
                    
                    switch item {
                    case .boolean(let setting):
                        title = setting.title
                        message = setting.description
                    case .integer(let setting):
                        title = setting.title
                        message = setting.description
                    case .selection(let setting):
                        title = setting.title
                        message = setting.description
                    default:
                        break
                    }
                    
                    if !title.isEmpty, let message, !message.isEmpty {
                        let contextualAction = UIContextualAction(style: .normal, title: nil) { action, view, completion in
                            let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
                            alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel) { action in
                                completion(true)
                            })
                            self.present(alertController, animated: true)
                        }
                        contextualAction.backgroundColor = .systemBlue
                        contextualAction.image = UIImage(systemName: "info")
                        actions.append(contextualAction)
                    }
                    
                    let resetContextualAction = UIContextualAction(style: .destructive, title: nil) { action, view, completion in
                        let alertController = UIAlertController(title: "Reset \(title)", message: "Resets the \(title) setting to its default value", preferredStyle: .alert)
                        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel) { action in
                            completion(true)
                        })
                        alertController.addAction(UIAlertAction(title: "Reset", style: .destructive, handler: { action in
                            completion(true)
                        }))
                        self.present(alertController, animated: true)
                    }
                    resetContextualAction.backgroundColor = .systemRed
                    resetContextualAction.image = UIImage(systemName: "arrow.counterclockwise")
                    // actions.append(resetContextualAction)
                }
            }
            
            return UISwipeActionsConfiguration(actions: actions)
        }
        
        collectionView.collectionViewLayout = UICollectionViewCompositionalLayout.list(using: configuration)
        
        let headerCellRegistration = UICollectionView.SupplementaryRegistration<UICollectionViewListCell>(elementKind: UICollectionView.elementKindSectionHeader) { supplementaryView, elementKind, indexPath in
            var contentConfiguration = UIListContentConfiguration.extraProminentInsetGroupedHeader()
            
            if let dataSource = self.dataSource {
                let snapshot = dataSource.snapshot()
                let section = snapshot.sectionIdentifiers[indexPath.section]
                if section.visible {
                    contentConfiguration.text = section.title
                    contentConfiguration.secondaryText = section.secondaryTitle
                }
            }
            
            supplementaryView.contentConfiguration = contentConfiguration
        }
        
        let filePickerCellRegistration = DefaultCells.filePickerCellRegistration
        let booleanCellRegistration = DefaultCells.booleanCellRegistration
        let inputIntegerCellRegistration = DefaultCells.inputIntegerCellRegistration
        let selectionCellRegistration = DefaultCells.selectionCellRegistration
        let tapCellRegistration = DefaultCells.tapCellRegistration
        
        dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView) { collectionView, indexPath, itemIdentifier in
            switch itemIdentifier {
            // case .empty(_):
            //     nil
            case .filePicker(let setting):
                collectionView.dequeueConfiguredReusableCell(using: filePickerCellRegistration, for: indexPath, item: setting)
            case .boolean(let setting):
                collectionView.dequeueConfiguredReusableCell(using: booleanCellRegistration, for: indexPath, item: setting)
            case .double(_):
                nil
            case .float(_):
                nil
            case .integer(let setting):
                collectionView.dequeueConfiguredReusableCell(using: inputIntegerCellRegistration, for: indexPath, item: setting)
            case .string(_):
                nil
            case .segmented(_):
                nil
            case .selection(let setting):
                collectionView.dequeueConfiguredReusableCell(using: selectionCellRegistration, for: indexPath, item: setting)
            case .tap(let setting):
                collectionView.dequeueConfiguredReusableCell(using: tapCellRegistration, for: indexPath, item: setting)
            }
        }
        
        if let dataSource {
            dataSource.supplementaryViewProvider = { collectionView, elementKind, indexPath in
                collectionView.dequeueConfiguredReusableSupplementary(using: headerCellRegistration, for: indexPath)
            }
            
            // if let ss = SelectedSnapshot.from(integer: UserDefaults.standard.integer(forKey: "folium.defaultSystemForLibrary")) {
            //     selectedSnapshot = ss
            // }
            
            populate()
            
            NotificationCenter.default.addObserver(forName: NSNotification.Name("extraFeaturesStatusDidChange"),
                                                   object: nil,
                                                   queue: .main) { notification in
                if let result = notification.object as? Bool {
                    Task {
                        if let dataSource = await self.dataSource {
                            if case .tap(let setting) = await dataSource.itemIdentifier(for: IndexPath(item: 0, section: 0)) {
                                await self.update(setting: setting, newValue: result, indexPath: IndexPath(item: 0, section: 0))
                            }
                        }
                    }
                }
            }
        }
    }
}

extension SettingsController {
    func populate() {
        guard let dataSource else {
            return
        }
        
        applicationSnapshot = SettingsSnapshot()
        guard var applicationSnapshot else {
            return
        }
        
        generateSnapshot(for: &applicationSnapshot, with: [
            .premiumExtraFeatures,
            .applicationGeneral,
            .emulationController
        ], type: ApplicationSettingsItems.self)
        self.applicationSnapshot = applicationSnapshot
        
        durianSnapshot = SettingsSnapshot()
        guard var durianSnapshot else {
            return
        }
        
        generateSnapshot(for: &durianSnapshot, with: [
            .coreGeneral,
            .graphicsGeneral,
            .durianGraphicsBackgroundLayers,
            .durianGraphicsLCD,
            .soundGeneral,
            .durianSoundVolume
        ], type: DurianSettingsItems.self)
        self.durianSnapshot = durianSnapshot
        
        grapeSnapshot = SettingsSnapshot()
        guard var grapeSnapshot else {
            return
        }
        
        generateSnapshot(for: &grapeSnapshot, with: [
            .coreGeneral,
            // .filesystemGeneral,
            .systemGeneral,
            .grapeSystemDSi,
            .grapeSystemStartup
        ], type: GrapeSettingsItems.self)
        self.grapeSnapshot = grapeSnapshot
        
        mandarineSnapshot = SettingsSnapshot()
        guard var mandarineSnapshot else {
            return
        }
        
        generateSnapshot(for: &mandarineSnapshot, with: [
            .debuggingGeneral,
            .graphicsGeneral,
            .mandarineGraphicsPGXP,
            .graphicsResolution,
            .soundGeneral,
            .systemGeneral
        ], type: MandarineSettingsItems.self)
        self.mandarineSnapshot = mandarineSnapshot
        
        if #available(iOS 26.0, *) {
            navigationItem.largeSubtitle = selectedSnapshot.system?.console ?? selectedSnapshot.string
            navigationItem.subtitle = navigationItem.largeSubtitle
        }
        
        Task {
            switch selectedSnapshot {
            case .application:
                await dataSource.apply(applicationSnapshot)
            case .durian:
                await dataSource.apply(durianSnapshot)
            case .grape:
                await dataSource.apply(grapeSnapshot)
            case .mango:
                await dataSource.apply(mandarineSnapshot)
            default:
                break
            }
        }
    }
    
    func generateSnapshot<T>(for snapshot: inout SettingsSnapshot, with sections: [SettingSection], type: T.Type) {
        snapshot.appendSections(sections)
        
        snapshot.sectionIdentifiers.forEach { section in
            switch T.self {
            case is ApplicationSettingsItems.Type:
                snapshot.appendItems(ApplicationSettingsItems.settings(for: section).map { item in
                    item.configuredSetting(controller: self, delegate: self)
                }, toSection: section)
            case is DurianSettingsItems.Type:
                snapshot.appendItems(DurianSettingsItems.settings(for: section).map { item in
                    item.configuredSetting(controller: self, delegate: self)
                }, toSection: section)
            case is GrapeSettingsItems.Type:
                snapshot.appendItems(GrapeSettingsItems.settings(for: section).map { item in
                    item.configuredSetting(controller: self, delegate: self)
                }, toSection: section)
            case is MandarineSettingsItems.Type:
                snapshot.appendItems(MandarineSettingsItems.settings(for: section).map { item in
                    item.configuredSetting(controller: self, delegate: self)
                }, toSection: section)
            default:
                break
            }
        }
    }
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        if let dataSource {
            let item = dataSource.itemIdentifier(for: indexPath)
            if case .tap(let setting) = item {
                setting.handler(self)
            } else {
                var title: String?
                var message: String?
                
                switch item {
                case .integer(let setting):
                    title = setting.title
                    message = setting.description
                    
                    if var message, !message.isEmpty {
                        message = message.trimmingCharacters(in: .whitespacesAndNewlines)
                        message.append("\n\n")
                        message.append("Minimum: \(setting.min), Maximum: \(setting.max)")
                    } else {
                       message = "Minimum: \(setting.min), Maximum: \(setting.max)"
                    }
                default:
                    break
                }
                
                let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
                alertController.addTextField { textField in
                    textField.keyboardType = .decimalPad
                    textField.placeholder = "Enter value"
                }
                alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                alertController.addAction(UIAlertAction(title: "Save", style: .default) { action in
                    if let textFields = alertController.textFields, let textField = textFields.first {
                        switch item {
                        case .integer(let setting):
                            if let text = textField.text, !text.isEmpty, let value = Int(text) {
                                if value >= setting.min, value <= setting.max {
                                    UserDefaults.standard.set(value, forKey: setting.key)
                                    
                                    self.didChange(inputInteger: setting, with: value, at: indexPath)
                                } else {
                                    let alertController = UIAlertController(title: "Invalid Value", message: "Entered value is not within the minimum and maximum values", preferredStyle: .alert)
                                    alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
                                    self.present(alertController, animated: true)
                                }
                            }
                        default:
                            break
                        }
                    }
                })
                alertController.preferredAction = alertController.actions.last
                present(alertController, animated: true)
            }
        }
    }
}

extension SettingsController : SettingsDelegate {
    nonisolated var id: UUID { UUID() }
    
    nonisolated func didChange(boolean setting: BooleanSetting, with newValue: Bool, at index: IndexPath) {
        UserDefaults.standard.set(newValue, forKey: setting.key)
        Task.detached {
            guard let tabController = await self.tabBarController as? TabController else {
                return
            }
            
            switch await self.selectedSnapshot {
            case .durian:
                for item in DurianSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        switch item {
                        case .hideBackgroundLayerScreen1:
                            await tabController.gamePopulationManager.durianSystem.setSetting(setting: await item.setting, value: newValue, index: 0)
                        case .hideBackgroundLayerScreen2:
                            await tabController.gamePopulationManager.durianSystem.setSetting(setting: await item.setting, value: newValue, index: 1)
                        default:
                            await tabController.gamePopulationManager.durianSystem.setSetting(setting: await item.setting, value: newValue)
                        }
                    }
                }
            case .grape:
                for item in GrapeSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.grapeSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            case .mandarine:
                for item in MandarineSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.mandarineSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            default:
                break
            }
        }
        
        Task {
            await MainActor.run {
                collectionView.deselectItem(at: index, animated: true)
            }
            
            await update(setting: setting, newValue: newValue, indexPath: index)
        }
    }
    
    nonisolated func didChange(inputInteger setting: InputIntegerSetting, with newValue: Int, at index: IndexPath) {
        UserDefaults.standard.set(newValue, forKey: setting.key)
        Task.detached {
            guard let tabController = await self.tabBarController as? TabController else {
                return
            }
            
            switch await self.selectedSnapshot {
            case .durian:
                for item in DurianSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.durianSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            case .grape:
                for item in GrapeSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.grapeSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            case .mandarine:
                for item in MandarineSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.mandarineSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            default:
                break
            }
        }
        
        Task {
            await MainActor.run {
                collectionView.deselectItem(at: index, animated: true)
            }

            await update(setting: setting, newValue: newValue, indexPath: index)
        }
    }
    
    nonisolated func didChange(selection setting: SelectionSetting, with newValue: Int, at index: IndexPath) {
        UserDefaults.standard.set(newValue, forKey: setting.key)
        Task.detached {
            guard let tabController = await self.tabBarController as? TabController else {
                return
            }
            
            switch await self.selectedSnapshot {
            case .durian:
                for item in DurianSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.durianSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            case .grape:
                for item in GrapeSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.grapeSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            case .mandarine:
                for item in MandarineSettingsItems.allCases {
                    if item.rawValue == setting.key {
                        await tabController.gamePopulationManager.mandarineSystem.setSetting(setting: await item.setting, value: newValue)
                    }
                }
            default:
                break
            }
        }
        
        Task {
            await MainActor.run {
                collectionView.deselectItem(at: index, animated: true)
            }

            await update(setting: setting, newValue: newValue, indexPath: index)
            
            // TODO: make this cleaner
            if let dataSource = await self.dataSource, setting.key == "grape.consoleModel" {
                let index = IndexPath(item: 0, section: 1)
                if let section = await dataSource.sectionIdentifier(for: index.section) {
                    var snapshot = await dataSource.snapshot()
                    let items = snapshot.itemIdentifiers(inSection: section)
                    
                    guard items.indices.contains(index.item), case .filePicker(var filePickerSetting) = items[index.item] else {
                        return
                    }

                    let oldItem = items[index.item]

                    filePickerSetting.enabled = UserDefaults.standard.integer(forKey: GrapeSettingsItems.consoleModel.rawValue) == 1

                    let newItem = SettingsItem.filePicker(filePickerSetting)

                    snapshot.deleteItems([oldItem])

                    if index.item + 1 < items.count {
                        snapshot.insertItems([newItem], beforeItem: items[index.item + 1])
                    } else {
                        snapshot.appendItems([newItem], toSection: section)
                    }
                    
                    snapshot.reconfigureItems([newItem])
                    
                    await dataSource.apply(snapshot)
                }
            }
        }
    }
    
    private func update<T, V>(setting: T, newValue: V, indexPath: IndexPath) async {
        guard let dataSource, let section = dataSource.sectionIdentifier(for: indexPath.section) else {
            return
        }
        
        var snapshot = dataSource.snapshot()
        let items = snapshot.itemIdentifiers(inSection: section)

        guard items.indices.contains(indexPath.item) else {
            return
        }
        
        var settingsItem: SettingsItem?
        switch setting {
        case var booleanSetting as BooleanSetting:
            let old = items[indexPath.item]

            if let bool = newValue as? Bool {
                booleanSetting.value = bool
            }

            settingsItem = .boolean(booleanSetting)

            snapshot.deleteItems([old])
        case var integerSetting as InputIntegerSetting:
            let old = items[indexPath.item]

            if let int = newValue as? Int {
                integerSetting.value = int
            }

            settingsItem = .integer(integerSetting)

            snapshot.deleteItems([old])
        case var selectionSetting as SelectionSetting:
            let old = items[indexPath.item]

            if let int = newValue as? Int {
                selectionSetting.value = int
            }

            settingsItem = .selection(selectionSetting)

            snapshot.deleteItems([old])
        case var tapSetting as TapSetting:
            let old = items[indexPath.item]

            if let bool = newValue as? Bool {
                tapSetting.color = bool ? .systemGreen : .tintColor
                tapSetting.title = bool ? "Purchased" : "Purchase"
            }

            settingsItem = .tap(tapSetting)

            snapshot.deleteItems([old])
        default:
            break
        }
        
        guard let settingsItem else {
            return
        }
        
        if indexPath.item + 1 < items.count {
            snapshot.insertItems([settingsItem], beforeItem: items[indexPath.item + 1])
        } else {
            snapshot.appendItems([settingsItem], toSection: section)
        }
        
        snapshot.reconfigureItems([settingsItem])

        await dataSource.apply(snapshot)
    }
}


/*
import SettingsKit
import StoreKit
import UIKit

import Cytrus
import Durian
import Grape
import Kiwi
import Mandarine
import Tomato

class SettingsController : UICollectionViewController {
    var selectedSnapshot: SelectedSnapshot = .application {
        didSet {
            guard let dataSource: UICollectionViewDiffableDataSource<SettingsHeaders, BaseSetting> else {
                return
            }
            
            if #available(iOS 26.0, *) {
                navigationItem.largeSubtitle = selectedSnapshot.system?.console ?? selectedSnapshot.string
                navigationItem.subtitle = navigationItem.largeSubtitle
            }
            
            Task {
                switch selectedSnapshot {
                case .application:
                    guard let applicationSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(applicationSnapshot)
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
                case .grape:
                    guard let grapeSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(grapeSnapshot)
                case .kiwi:
                    guard let kiwiSnapshot else {
                        return
                    }
                    
                    await dataSource.apply(kiwiSnapshot)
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
    
    var dataSource: UICollectionViewDiffableDataSource<SettingsHeaders, BaseSetting>? = nil
    
    var applicationSnapshot: NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>? = nil
    var cytrusSnapshot: NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>? = nil
    var durianSnapshot: NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>? = nil
    var grapeSnapshot: NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>? = nil
    var kiwiSnapshot: NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>? = nil
    var mandarineSnapshot: NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>? = nil
    var tomatoSnapshot: NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>? = nil
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if let navigationController {
            navigationController.navigationBar.prefersLargeTitles = true
        }
        
        if #available(iOS 26.0, *) {
            navigationItem.largeTitle = "Settings"
            navigationItem.title = navigationItem.largeTitle
        } else {
            navigationItem.title = "Settings"
        }
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), menu: UIMenu(children: [
            UIMenu(options: .displayInline, children: [
                UIAction(title: "Application", image: UIImage(systemName: "app.grid")) { action in
                    self.selectedSnapshot = .application
                }
            ]),
            UIMenu(title: "Bandai", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "WonderSwan", subtitle: "+ WonderSwan Color") { action in
                    self.selectedSnapshot = .durian
                }
            ]),
            UIMenu(title: "Coleco", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "ColecoVision", attributes: .disabled) { action in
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
                UIAction(title: "Nintendo Entertainment System", attributes: .disabled) { action in
                    self.selectedSnapshot = .mango
                },
                UIAction(title: "Super Nintendo Entertainment System", attributes: .disabled) { action in
                    self.selectedSnapshot = .lychee
                }
            ]),
            UIMenu(title: "SEGA", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "Genesis", subtitle: "+ Mega Drive", attributes: .disabled) { action in
                    self.selectedSnapshot = .plum
                }
            ]),
            UIMenu(title: "Sony", image: UIImage(systemName: "cpu"), children: [
                UIAction(title: "PlayStation 1", attributes: .disabled) { action in
                    self.selectedSnapshot = .mandarine
                }
            ])
        ]))
        navigationItem.style = .browser
        view.backgroundColor = .systemBackground
        
        if #available(iOS 26.0, *) {
            collectionView.bottomEdgeEffect.style = .soft
            collectionView.topEdgeEffect.style = .soft
        }
        
        var configuration: UICollectionLayoutListConfiguration = UICollectionLayoutListConfiguration(appearance: .insetGrouped)
        configuration.headerMode = .supplementary
        configuration.trailingSwipeActionsConfigurationProvider = { indexPath in
            guard let dataSource = self.dataSource, let item: BaseSetting = dataSource.itemIdentifier(for: indexPath), !item.details.isNil else {
                return UISwipeActionsConfiguration()
            }
            
            let informationContextualAction: UIContextualAction = UIContextualAction(style: .normal, title: nil, handler: { action, view, performed in
                let alertController: UIAlertController = UIAlertController(title: item.title, message: item.details, preferredStyle: .alert)
                alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel) { action in
                    performed(true)
                })
                self.present(alertController, animated: true)
            })
            informationContextualAction.backgroundColor = .systemBlue
            informationContextualAction.image = UIImage(systemName: "info")
            
            return UISwipeActionsConfiguration(actions: [
                informationContextualAction
            ])
        }
        
        collectionView.collectionViewLayout = UICollectionViewCompositionalLayout.list(using: configuration)
        
        let blankSettingsCellRegistration = UICollectionView.CellRegistration<UICollectionViewListCell, BlankSetting> { cell, indexPath, itemIdentifier in
            cell.contentConfiguration = UIListContentConfiguration.cell()
        }
        
        let headerCellRegistration = UICollectionView.SupplementaryRegistration<UICollectionViewListCell>(elementKind: UICollectionView.elementKindSectionHeader) { supplementaryView, elementKind, indexPath in
            var contentConfiguration = UIListContentConfiguration.extraProminentInsetGroupedHeader()
            
            if let dataSource = self.dataSource {
                let snapshot = dataSource.snapshot()
                
                contentConfiguration.text = snapshot.sectionIdentifiers[indexPath.section].header.text
                contentConfiguration.secondaryText = snapshot.sectionIdentifiers[indexPath.section].header.secondaryText
            }
            
            contentConfiguration.secondaryTextProperties.color = .secondaryLabel
            supplementaryView.contentConfiguration = contentConfiguration
        }
        
        let boolCell: UICollectionView.CellRegistration<UICollectionViewListCell, BoolSetting> = CellManager.Settings.boolCell
        let inputNumberCell: UICollectionView.CellRegistration<UICollectionViewListCell, InputNumberSetting> = CellManager.Settings.inputNumberCell
        let inputStringCell: UICollectionView.CellRegistration<UICollectionViewListCell, InputStringSetting> = CellManager.Settings.inputStringCell
        let segmentedCell: UICollectionView.CellRegistration<UICollectionViewListCell, SegmentedSetting> = CellManager.Settings.segmentedCell(self)
        let selectionCell: UICollectionView.CellRegistration<UICollectionViewListCell, SelectionSetting> = CellManager.Settings.selectionCell
        let stepperCell: UICollectionView.CellRegistration<UICollectionViewListCell, StepperSetting> = CellManager.Settings.stepperCell
        let tapCell: UICollectionView.CellRegistration<UICollectionViewListCell, TapSetting> = CellManager.Settings.tapCell
        
        dataSource = UICollectionViewDiffableDataSource<SettingsHeaders, BaseSetting>(collectionView: collectionView) { collectionView, indexPath, itemIdentifier in
            switch itemIdentifier {
            case let blankSetting as BlankSetting:
                collectionView.dequeueConfiguredReusableCell(using: blankSettingsCellRegistration, for: indexPath, item: blankSetting)
            case let boolSetting as BoolSetting:
                collectionView.dequeueConfiguredReusableCell(using: boolCell, for: indexPath, item: boolSetting)
            case let inputNumberSetting as InputNumberSetting:
                collectionView.dequeueConfiguredReusableCell(using: inputNumberCell, for: indexPath, item: inputNumberSetting)
            case let inputStringSetting as InputStringSetting:
                collectionView.dequeueConfiguredReusableCell(using: inputStringCell, for: indexPath, item: inputStringSetting)
            case let segmentedSetting as SegmentedSetting:
                collectionView.dequeueConfiguredReusableCell(using: segmentedCell, for: indexPath, item: segmentedSetting)
            case let stepperSetting as StepperSetting:
                collectionView.dequeueConfiguredReusableCell(using: stepperCell, for: indexPath, item: stepperSetting)
            case let selectionSetting as SelectionSetting:
                collectionView.dequeueConfiguredReusableCell(using: selectionCell, for: indexPath, item: selectionSetting)
            case let tapSetting as TapSetting:
                collectionView.dequeueConfiguredReusableCell(using: tapCell, for: indexPath, item: tapSetting)
            default:
                nil
            }
        }
        
        guard let dataSource else {
            return
        }
        
        dataSource.supplementaryViewProvider = { collectionView, elementKind, indexPath in
            collectionView.dequeueConfiguredReusableSupplementary(using: headerCellRegistration, for: indexPath)
        }
        
        // if let defaultSystemForLibrary: String = UserDefaults.standard.string(forKey: "folium.defaultSystemForLibrary"),
        //    let ss: SelectedSnapshot = SelectedSnapshot.from(string: defaultSystemForLibrary) {
        //     if [.application, .kiwi, .tomato].contains(ss) {
        //         selectedSnapshot = ss
        //     }
        // }
        
        populateSettings()
        
        NotificationCenter.default.addObserver(forName: NSNotification.Name("extraFeaturesStatusDidChange"),
                                               object: nil,
                                               queue: .main) { notification in
            Task {
                await self.populateSettings()
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if #available(iOS 18.0, *), let tabBarController {
            tabBarController.setTabBarHidden(false, animated: true)
        }
    }
    
    func generateSnapshot<T>(for snapshot: inout NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>, with headers: [SettingsHeaders], type: T.Type) {
        snapshot.appendSections(headers)
        
        snapshot.sectionIdentifiers.forEach { header in
            switch T.self {
            case is ApplicationSettingsItems.Type:
                snapshot.appendItems(ApplicationSettingsItems.settings(header).map { item in
                    item.setting(self)
                }, toSection: header)
            case is CytrusSettingsItems.Type:
                snapshot.appendItems(CytrusSettingsItems.settings(header).map { item in
                    item.setting(self)
                }, toSection: header)
            case is DurianSettingsItems.Type:
                snapshot.appendItems(DurianSettingsItems.settings(for: header).map { item in
                    item.configuredSetting(with: self)
                }, toSection: header)
            case is GrapeSettingsItems.Type:
                snapshot.appendItems(GrapeSettingsItems.settings(header).map { item in
                    item.setting(self)
                }, toSection: header)
            case is KiwiSettingsItems.Type:
                snapshot.appendItems(KiwiSettingsItems.settings(header).map { item in
                    item.setting(self)
                }, toSection: header)
            case is MandarineSettingsItems.Type:
                snapshot.appendItems(MandarineSettingsItems.settings(header).map { item in
                    item.setting(self)
                }, toSection: header)
            case is TomatoSettingsItems.Type:
                snapshot.appendItems(TomatoSettingsItems.settings(header).map { item in
                    item.setting(self)
                }, toSection: header)
            default:
                break
            }
        }
    }
    
    func populateSettings() {
        guard let dataSource else {
            return
        }
        
        applicationSnapshot = NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>()
        cytrusSnapshot = NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>()
        durianSnapshot = NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>()
        grapeSnapshot = NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>()
        kiwiSnapshot = NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>()
        mandarineSnapshot = NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>()
        tomatoSnapshot = NSDiffableDataSourceSnapshot<SettingsHeaders, BaseSetting>()
        guard var applicationSnapshot, var cytrusSnapshot, var durianSnapshot, var grapeSnapshot,
              var kiwiSnapshot, var mandarineSnapshot, var tomatoSnapshot else {
            return
        }
        
        generateSnapshot(for: &applicationSnapshot, with: [
            .premiumExtraFeatures,
            .general,
            .libraryGeneral
        ], type: ApplicationSettingsItems.self)
        self.applicationSnapshot = applicationSnapshot
        
        generateSnapshot(for: &cytrusSnapshot, with: SettingsHeaders.cytrusHeaders, type: CytrusSettingsItems.self)
        self.cytrusSnapshot = cytrusSnapshot
        
        generateSnapshot(for: &durianSnapshot, with: [
            .coreGeneral,
            .graphicsGeneral,
            .soundGeneral
        ], type: DurianSettingsItems.self)
        self.durianSnapshot = durianSnapshot
        
        generateSnapshot(for: &grapeSnapshot, with: [
            .general,
            .coreGeneral
        ], type: GrapeSettingsItems.self)
        self.grapeSnapshot = grapeSnapshot
        
        generateSnapshot(for: &kiwiSnapshot, with: [
            .graphicsGeneral
        ], type: KiwiSettingsItems.self)
        self.kiwiSnapshot = kiwiSnapshot
        
        generateSnapshot(for: &mandarineSnapshot, with: [
            .debuggingGeneral,
            .graphicsGeneral,
            .graphicsResolution,
            .soundGeneral,
            .systemGeneral
        ], type: MandarineSettingsItems.self)
        self.mandarineSnapshot = mandarineSnapshot
        
        generateSnapshot(for: &tomatoSnapshot, with: [
            .general,
            .graphicsGeneral
        ], type: TomatoSettingsItems.self)
        self.tomatoSnapshot = tomatoSnapshot
        
        Task {
            if #available(iOS 26.0, *) {
                navigationItem.largeSubtitle = selectedSnapshot.system?.console ?? selectedSnapshot.string
                navigationItem.subtitle = navigationItem.largeSubtitle
            }
            
            switch selectedSnapshot {
            case .application:
                await dataSource.apply(applicationSnapshot)
            case .cherry:
                break
            case .cytrus:
                // await dataSource.apply(cytrusSnapshot)
                break
            case .durian:
                await dataSource.apply(durianSnapshot)
            case .grape:
                await dataSource.apply(grapeSnapshot)
            case .guava:
                break
            case .kiwi:
                await dataSource.apply(kiwiSnapshot)
            case .lychee:
                break
            case .mandarine:
                // await dataSource.apply(mandarineSnapshot)
                break
            case .mango:
                break
            case .plum:
                break
            case .tomato:
                await dataSource.apply(tomatoSnapshot)
            }
        }
    }
}

extension SettingsController {
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let dataSource else {
            return
        }
        
        switch dataSource.itemIdentifier(for: indexPath) {
        case let inputSetting as InputNumberSetting:
            if !inputSetting.isEnabled {
                return
            }
            
            let alertController = UIAlertController(title: inputSetting.title,
                                                    message: "Min: \(Int(inputSetting.min)), Max: \(Int(inputSetting.max))",
                                                    preferredStyle: .alert)
            alertController.addTextField { textField in
                textField.keyboardType = .numberPad
            }
            alertController.addAction(.init(title: "Cancel", style: .cancel))
            alertController.addAction(.init(title: "Save", style: .default, handler: { _ in
                guard let textFields = alertController.textFields, let textField = textFields.first, let value = textField.text as? NSString else {
                    return
                }
                
                UserDefaults.standard.set(value.doubleValue, forKey: inputSetting.key)
                if let delegate = inputSetting.delegate {
                    delegate.didChangeSetting(at: indexPath)
                }
            }))
            present(alertController, animated: true)
        case let inputSetting as InputStringSetting:
            let alertController = UIAlertController(title: inputSetting.title,
                                                    message: inputSetting.details,
                                                    preferredStyle: .alert)
            alertController.addTextField { textField in
                textField.placeholder = inputSetting.placeholder
            }
            
            alertController.addAction(.init(title: "Cancel", style: .cancel))
            alertController.addAction(.init(title: "Save", style: .default, handler: { _ in
                guard let textFields = alertController.textFields, let textField = textFields.first, let value = textField.text else {
                    return
                }
                
                UserDefaults.standard.set(value, forKey: inputSetting.key)
                if let delegate = inputSetting.delegate {
                    inputSetting.action()
                    delegate.didChangeSetting(at: indexPath)
                }
            }))
            present(alertController, animated: true)
        case let tapSetting as TapSetting:
            tapSetting.handler(self)
        default:
            break
        }
    }
}

extension SettingsController : SettingDelegate {
    func didChangeSetting(at indexPath: IndexPath) {
        guard let dataSource: UICollectionViewDiffableDataSource<SettingsHeaders, BaseSetting> else {
            return
        }
        
        guard let sectionIdentifier: SettingsHeaders = dataSource.sectionIdentifier(for: indexPath.section) else {
            return
        }
        
        var snapshot = dataSource.snapshot()
        let item = snapshot.itemIdentifiers(inSection: sectionIdentifier)[indexPath.item]
        
        guard let tabController: TabController = tabBarController as? TabController else {
            return
        }
        
        switch selectedSnapshot {
        case .application:
            Task {
                switch item {
                case let boolSetting as BoolSetting:
                    boolSetting.value = UserDefaults.standard.bool(forKey: boolSetting.key)
                case let selectionSetting as SelectionSetting:
                    selectionSetting.selectedValue = UserDefaults.standard.value(forKey: selectionSetting.key)
                default:
                    break
                }
            }
        case .cherry:
            break
        case .cytrus:
            Task {
                switch item {
                case let boolSetting as BoolSetting:
                    boolSetting.value = UserDefaults.standard.bool(forKey: boolSetting.key)
                    
                    guard let setting = CytrusSettingsItems.settings.first(where: { key, value in key.rawValue == boolSetting.key }) else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.cytrusSystem.setSetting(setting: setting.value.setting, value: boolSetting.value)
                case let inputNumberSetting as InputNumberSetting:
                    inputNumberSetting.value = UserDefaults.standard.double(forKey: inputNumberSetting.key)
                    
                    guard let setting = CytrusSettingsItems.settings.first(where: { key, value in key.rawValue == inputNumberSetting.key }) else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.cytrusSystem.setSetting(setting: setting.value.setting, value: inputNumberSetting.value)
                case let inputStringSetting as InputStringSetting:
                    inputStringSetting.value = UserDefaults.standard.string(forKey: inputStringSetting.key)
                    
                    guard let setting = CytrusSettingsItems.settings.first(where: { key, value in key.rawValue == inputStringSetting.key }) else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.cytrusSystem.setSetting(setting: setting.value.setting, value: inputStringSetting.value)
                case let segmentedSetting as SegmentedSetting:
                    segmentedSetting.selectedValue = UserDefaults.standard.value(forKey: segmentedSetting.key)
                    
                    guard let setting = CytrusSettingsItems.settings.first(where: { key, value in key.rawValue == segmentedSetting.key }) else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.cytrusSystem.setSetting(setting: setting.value.setting, value: segmentedSetting.selectedValue)
                case let stepperSetting as StepperSetting:
                    stepperSetting.value = UserDefaults.standard.double(forKey: stepperSetting.key)
                case let selectionSetting as SelectionSetting:
                    selectionSetting.selectedValue = UserDefaults.standard.value(forKey: selectionSetting.key)
                    
                    guard let setting = CytrusSettingsItems.settings.first(where: { key, value in key.rawValue == selectionSetting.key }) else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.cytrusSystem.setSetting(setting: setting.value.setting, value: selectionSetting.selectedValue)
                default:
                    break
                }
            }
        case .durian:
            break
            /*
            Task {
                switch item {
                case let boolSetting as BoolSetting:
                    boolSetting.value = UserDefaults.standard.bool(forKey: boolSetting.key)
                    
                    guard let setting: durian.SETTING = [
                        DurianSettingsItems.adjustColours.rawValue : durian.SETTING.ADJUST_COLOURS,
                        DurianSettingsItems.blendFrames.rawValue : durian.SETTING.BLEND_FRAMES,
                        DurianSettingsItems.showIcons.rawValue : durian.SETTING.SHOW_ICONS
                    ][boolSetting.key] else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.durianSystem.setSetting(setting: setting, value: boolSetting.value)
                case let selectionSetting as SelectionSetting:
                    selectionSetting.selectedValue = UserDefaults.standard.integer(forKey: selectionSetting.key)
                    
                    guard let setting: durian.SETTING = [
                        DurianSettingsItems.consoleModel.rawValue : durian.SETTING.CONSOLE_MODEL
                    ][selectionSetting.key] else {
                        return
                    }
                    
                    switch selectionSetting.selectedValue {
                    case let int as Int:
                        await tabController.gamePopulationManager.durianSystem.setSetting(setting: setting, value: int)
                    default:
                        break
                    }
                default:
                    break
                }
            }
             */
        case .grape:
            Task {
                switch item {
                case let boolSetting as BoolSetting:
                    boolSetting.value = UserDefaults.standard.bool(forKey: boolSetting.key)
                    
                    guard let setting: grape.SETTING = [
                        GrapeSettingsItems.skipBootScreen.rawValue : grape.SETTING.SKIP_BOOT_SCREEN
                    ][boolSetting.key] else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.grapeSystem.setSetting(setting: setting, value: boolSetting.value)
                case let selectionSetting as SelectionSetting:
                    selectionSetting.selectedValue = UserDefaults.standard.integer(forKey: selectionSetting.key)
                    
                    guard let setting: grape.SETTING = [
                        GrapeSettingsItems.consoleModel.rawValue : grape.SETTING.CONSOLE_MODEL
                    ][selectionSetting.key] else {
                        return
                    }
                    
                    switch selectionSetting.selectedValue {
                    case let int as Int:
                        await tabController.gamePopulationManager.grapeSystem.setSetting(setting: setting, value: int)
                    default:
                        break
                    }
                default:
                    break
                }
            }
        case .guava:
            break
        case .kiwi:
            Task {
                switch item {
                case let boolSetting as BoolSetting:
                    boolSetting.value = UserDefaults.standard.bool(forKey: boolSetting.key)
                    
                    guard let setting: kiwi.SETTING = [
                        KiwiSettingsItems.adjustColours.rawValue : kiwi.SETTING.ADJUST_COLOURS,
                        KiwiSettingsItems.blendFrames.rawValue : kiwi.SETTING.BLEND_FRAMES
                    ][boolSetting.key] else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.kiwiSystem.setSetting(setting: setting, value: boolSetting.value)
                default:
                    break
                }
            }
        case .lychee:
            break
        case .mandarine:
            Task {
                switch item {
                case let boolSetting as BoolSetting:
                    boolSetting.value = UserDefaults.standard.bool(forKey: boolSetting.key)
                    
                    guard let setting: mandarine.SETTING = [
                        MandarineSettingsItems.extendedMemory.rawValue : mandarine.SETTING.EXTENDED_MEMORY,
                        MandarineSettingsItems.forceNTSC.rawValue : mandarine.SETTING.FORCE_NTSC,
                        MandarineSettingsItems.forceWidescreen.rawValue : mandarine.SETTING.FORCE_WIDESCREEN,
                        MandarineSettingsItems.logBios.rawValue : mandarine.SETTING.LOG_BIOS,
                        MandarineSettingsItems.logCdrom.rawValue : mandarine.SETTING.LOG_CDROM,
                        MandarineSettingsItems.logController.rawValue : mandarine.SETTING.LOG_CONTROLLER,
                        MandarineSettingsItems.logDma.rawValue : mandarine.SETTING.LOG_DMA,
                        MandarineSettingsItems.logGpu.rawValue : mandarine.SETTING.LOG_GPU,
                        MandarineSettingsItems.logGte.rawValue : mandarine.SETTING.LOG_GTE,
                        MandarineSettingsItems.logMdec.rawValue : mandarine.SETTING.LOG_MDEC,
                        MandarineSettingsItems.logMemoryCard.rawValue : mandarine.SETTING.LOG_MEMORY_CARD,
                        MandarineSettingsItems.logMemoryControl.rawValue : mandarine.SETTING.LOG_MEMORY_CONTROL,
                        MandarineSettingsItems.logSpu.rawValue : mandarine.SETTING.LOG_SPU,
                        MandarineSettingsItems.logSystem.rawValue : mandarine.SETTING.LOG_SYSTEM,
                        MandarineSettingsItems.nativeTextureFormat.rawValue : mandarine.SETTING.NATIVE_TEXTURE_FORMAT,
                        MandarineSettingsItems.preserveState.rawValue : mandarine.SETTING.PRESERVE_STATE,
                        MandarineSettingsItems.soundEnabled.rawValue : mandarine.SETTING.SOUND_ENABLED,
                        MandarineSettingsItems.timeTravel.rawValue : mandarine.SETTING.TIME_TRAVEL,
                        MandarineSettingsItems.vsync.rawValue : mandarine.SETTING.VSYNC,
                        MandarineSettingsItems.widescreen.rawValue : mandarine.SETTING.WIDESCREEN
                    ][boolSetting.key] else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.mandarineSystem.setSetting(setting: setting, value: boolSetting.value)
                default:
                    break
                }
            }
        case .mango:
            break
        case .plum:
            break
        case .tomato:
            Task {
                switch item {
                case let boolSetting as BoolSetting:
                    boolSetting.value = UserDefaults.standard.bool(forKey: boolSetting.key)
                    
                    guard let setting: tomato.SETTING = [
                        TomatoSettingsItems.skipBootScreen.rawValue : tomato.SETTING.SKIP_BOOT_SCREEN,
                        
                        TomatoSettingsItems.adjustColours.rawValue : tomato.SETTING.ADJUST_COLOURS,
                        TomatoSettingsItems.blendFrames.rawValue : tomato.SETTING.BLEND_FRAMES,
                        TomatoSettingsItems.frameSkipping.rawValue : tomato.SETTING.FRAME_SKIPPING
                    ][boolSetting.key] else {
                        return
                    }
                    
                    await tabController.gamePopulationManager.tomatoSystem.setSetting(setting: setting, value: boolSetting.value)
                default:
                    break
                }
            }
        }
        
        snapshot.reloadItems([item])
        Task {
            await dataSource.apply(snapshot)
        }
    }
}
*/
