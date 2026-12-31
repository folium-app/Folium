//
//  TabController.swift
//  Folium
//
//  Created by Jarrod Norwell on 3/6/2026.
//

import UIKit

class TabController : UITabBarController {
    var item: LibraryItem? = nil
    
    let directoryManager: DirectoryManager
    let gamePopulationManager: GamePopulationManager
    
    init(directoryManager: DirectoryManager, gamePopulationManager: GamePopulationManager) {
        self.directoryManager = directoryManager
        self.gamePopulationManager = gamePopulationManager
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        if #available(iOS 18.0, *) {
            tabs = [
                UITab(title: "Games", image: UIImage(systemName: "opticaldisc.fill"), identifier: "games") { tab in
                    UINavigationController(rootViewController: GamesController(collectionViewLayout: LayoutManager.shared.library))
                },
                UITab(title: "Emulation", image: UIImage(systemName: "gamecontroller.fill"), identifier: "emulation") { tab in
                    NoEmulationController()
                },
                UITab(title: "Settings", image: UIImage(systemName: "gearshape.fill"), identifier: "settings") { tab in
                    UINavigationController(rootViewController: SettingsController(collectionViewLayout: UICollectionViewLayout()))
                }
            ]
        } else {
            let gamesController: UINavigationController = UINavigationController(rootViewController: GamesController(collectionViewLayout: LayoutManager.shared.library))
            gamesController.tabBarItem = UITabBarItem(title: "Games", image: UIImage(systemName: "opticaldisc.fill"), tag: .gamesController)
            
            let emulationController: NoEmulationController = NoEmulationController()
            emulationController.tabBarItem = UITabBarItem(title: "Emulation", image: UIImage(systemName: "gamecontroller.fill"), tag: .emulationController)
            
            let settingsController: UINavigationController = UINavigationController(rootViewController: SettingsController(collectionViewLayout: UICollectionViewLayout()))
            settingsController.tabBarItem = UITabBarItem(title: "Settings", image: UIImage(systemName: "gearshape.fill"), tag: .settingsController)
            
            viewControllers = [
                gamesController,
                emulationController,
                settingsController
            ]
        }
    }
    
    func switchEmulationController(with controller: UIViewController) {
        if #available(iOS 18.0, *) {
            var old: [UITab] = tabs
            old[.emulationController] = UITab(title: "Emulation", image: UIImage(systemName: "gamecontroller.fill"), identifier: "emulation") { tab in
                controller
            }
            
            if controller is GenericEmulationController || controller is ScreensController {
                old[.emulationController].badgeValue = "1"
            }
            
            tabs = old
        } else {
            let viewControllers: [UIViewController]? = viewControllers
            if var viewControllers {
                viewControllers[.emulationController] = controller
                
                if controller is GenericEmulationController || controller is ScreensController {
                    viewControllers[.emulationController].tabBarItem.badgeValue = "1"
                }
            }
            
            self.viewControllers = viewControllers
        }
    }
    
    func switchSettingsSnapshot(for selectedSnapshot: SelectedSnapshot) {
        if #available(iOS 18.0, *) {
            if let tab: UITab = tabs.last {
                if let navigationController: UINavigationController = tab.viewController as? UINavigationController {
                    if let settingsController: SettingsController = navigationController.viewControllers.first as? SettingsController {
                        settingsController.selectedSnapshot = selectedSnapshot
                    }
                }
            }
        } else {
            if let viewControllers: [UIViewController], let viewController: UIViewController = viewControllers.last {
                if let navigationController: UINavigationController = viewController as? UINavigationController {
                    if let settingsController: SettingsController = navigationController.viewControllers.first as? SettingsController {
                        settingsController.selectedSnapshot = selectedSnapshot
                    }
                }
            }
        }
    }
}
