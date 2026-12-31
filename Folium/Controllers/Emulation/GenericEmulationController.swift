//
//  GenericEmulationController.swift
//  Folium
//
//  Created by Jarrod Norwell on 31/12/2026.
//

import Foundation
import MetalKit
import UIKit

import CemuCore
import Cherry
import Cytrus
import LudaraCore
import Mandarine
import PPSSPPKit
import Tomato

final class GenericEmulationController : UIViewController {
    var gamepadController: OnScreenGamepadViewController
    var libraryItem: LibraryItem
    init(libraryItem: LibraryItem) {
        switch libraryItem {
        case .apricot(_):
            gamepadController = OnScreenGamepadViewController(style: .wiiU)
            gamepadController.isSecondDisplayEnabled = true
        case .banana(_):
            gamepadController = OnScreenGamepadViewController(style: .psp)
        case .cherry(_):
            gamepadController = OnScreenGamepadViewController(style: .colecoVision)
        case .cytrus(_):
            gamepadController = OnScreenGamepadViewController(style: .nintendo3DS)
            gamepadController.isSecondDisplayEnabled = true
        case .durian(_):
            gamepadController = OnScreenGamepadViewController(style: .wonderSwan)
        case .fig(_):
            gamepadController = OnScreenGamepadViewController(style: .psVita)
        case .grape(_):
            gamepadController = OnScreenGamepadViewController(style: .nintendoDS)
            gamepadController.isSecondDisplayEnabled = true
        case .guava(_):
            gamepadController = OnScreenGamepadViewController(style: .psp)
        case .kiwi(_):
            gamepadController = OnScreenGamepadViewController(style: .nes)
        case .lychee(_):
            gamepadController = OnScreenGamepadViewController(style: .snes)
        case .mandarine(_):
            gamepadController = OnScreenGamepadViewController(style: .playStation)
        case .mango(_):
            gamepadController = OnScreenGamepadViewController(style: .nes)
        case .plum(_):
            gamepadController = OnScreenGamepadViewController(style: .genesis)
        case .soursop(_):
            gamepadController = OnScreenGamepadViewController(style: .playStation)
        case .strawberry(_):
            gamepadController = OnScreenGamepadViewController(style: .nintendo)
        case .tomato(_):
            gamepadController = OnScreenGamepadViewController(style: .gameBoyAdvance)
        }
        self.libraryItem = libraryItem
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .landscapeRight }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        gamepadController.delegate = self
        switch libraryItem {
        case .apricot(let item):
            let primaryView = MTKView()
            let secondaryView = MTKView()
            if #available(iOS 26.0, *) {
                primaryView.clipsToBounds = true
                primaryView.cornerConfiguration = .corners(radius: .fixed(32))
                secondaryView.clipsToBounds = true
                secondaryView.cornerConfiguration = .corners(radius: .fixed(32))
            }
            
            gamepadController.menu = UIMenu(preferredElementSize: .medium, children: [
                UIDeferredMenuElement.uncached { completion in
                    completion([
                        UIAction(title: item.actorSystem.isPaused ? "Resume" : "Pause",
                                 image: UIImage(systemName: item.actorSystem.isPaused ? "play.fill" : "pause.fill")) { action in
                                     if item.actorSystem.isPaused {
                                         item.actorSystem.isPaused = false
                                     } else {
                                         item.actorSystem.isPaused = true
                                     }
                                 },
                        UIAction(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                            item.actorSystem.stop()
                            
                            if let tabController: TabController = self.tabBarController as? TabController {
                                tabController.item = nil
                                
                                tabController.selectedIndex = .gamesController
                                tabController.switchEmulationController(with: NoEmulationController())
                                tabController.switchSettingsSnapshot(for: .application)
                            }
                        }
                     ])
                }
             ])
            
            gamepadController.stickBoundary = .circle
            gamepadController.stickDeadZone = 0.05
            gamepadController.stickMinValue = -1
            gamepadController.stickMaxValue = 1
            gamepadController.stickTravel = 0.5
            gamepadController.setGameView(primaryView, on: .first)
            gamepadController.setGameView(secondaryView, on: .second)
        case .banana(let item):
            let primaryView = MTKView()
            if #available(iOS 26.0, *) {
                primaryView.clipsToBounds = true
                primaryView.cornerConfiguration = .corners(radius: .fixed(32))
            }
            
            gamepadController.menu = UIMenu(preferredElementSize: .medium, children: [
                UIDeferredMenuElement.uncached { completion in
                    completion([
                        UIAction.async(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                            await item.actorSystem.stop()
                            
                            if let tabController: TabController = self.tabBarController as? TabController {
                                tabController.item = nil
                                
                                tabController.selectedIndex = .gamesController
                                tabController.switchEmulationController(with: NoEmulationController())
                                tabController.switchSettingsSnapshot(for: .application)
                            }
                        }
                    ])
                }
            ])
            
            gamepadController.stickBoundary = .circle
            gamepadController.stickDeadZone = 0.05
            gamepadController.stickMinValue = -1
            gamepadController.stickMaxValue = 1
            gamepadController.stickTravel = 0.5
            gamepadController.setGameView(primaryView, on: .first)
        case .cherry(let item):
            let primaryView = UIImageView()
            if #available(iOS 26.0, *) {
                primaryView.clipsToBounds = true
                primaryView.cornerConfiguration = .corners(radius: .fixed(32))
            }
            
            gamepadController.menu = UIMenu(children: [
                UIDeferredMenuElement.uncached { completion in
                    let extraFeaturesPurchased: Bool = UserDefaults.standard.bool(forKey: "extraFeaturesPurchased")
                    let indexes: ClosedRange<Int> = 0...(extraFeaturesPurchased ? 7 : 2)
                    
                    Task {
                        completion([
                            UIMenu(options: .displayInline, preferredElementSize: .medium, children: [
                                UIMenu(title: "Load", image: UIImage(systemName: "square.and.arrow.up"), children: await indexes.asyncMap  { index in
                                    UIAction.async(title: "State \(index + 1)", attributes: await item.actorSystem.saveStateExists(for: index) ? [] : .disabled) { action in
                                        await item.actorSystem.saveStateLoad(for: index)
                                        self.notifySuccess()
                                    }
                                }.reversed()),
                                UIMenu(title: "Save", image: UIImage(systemName: "square.and.arrow.down"), children: await indexes.asyncMap { index in
                                    UIAction.async(title: "State \(index + 1)") { action in
                                        if await item.actorSystem.saveStateExists(for: index) {
                                            let alertController: UIAlertController = UIAlertController(title: "Overwrite Save State?",
                                                                                                       message: "A save state already exists for this slot. Are you sure you want to overwrite it?",
                                                                                                       preferredStyle: .alert)
                                            alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
                                            alertController.addAction(UIAlertAction(title: "Overwrite", style: .destructive) { action in
                                                Task {
                                                    await item.actorSystem.saveStateSave(for: index)
                                                    self.notifySuccess()
                                                }
                                            })
                                            self.present(alertController, animated: true)
                                        } else {
                                            await item.actorSystem.saveStateSave(for: index)
                                            self.notifySuccess()
                                        }
                                    }
                                }.reversed()),
                                UIMenu(title: "Delete", image: UIImage(systemName: "trash"), options: .destructive, children: await indexes.asyncMap { index in
                                    UIAction.async(title: "State \(index + 1)", attributes: await item.actorSystem.saveStateExists(for: index) ? .destructive : .disabled) { action in
                                        let alertController: UIAlertController = UIAlertController(title: "Delete Save State?",
                                                                                                   message: "Deleting this save state is destructive and cannot be undone",
                                                                                                   preferredStyle: .alert)
                                        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
                                        alertController.addAction(UIAlertAction(title: "Delete", style: .destructive) { action in
                                            _ = Task {
                                                try FileManager.default.removeItem(atPath: item.actorSystem.saveStatePath(for: index))
                                                self.notifySuccess()
                                            }
                                        })
                                        self.present(alertController, animated: true)
                                    }
                                }.reversed())
                            ]),
                            UIMenu(options: .displayInline, preferredElementSize: .medium, children: [
                                UIAction.async(title: await item.actorSystem.paused ? "Resume" : "Pause",
                                               image: UIImage(systemName: await item.actorSystem.paused ? "play.fill" : "pause.fill")) { action in
                                                   if await item.actorSystem.paused {
                                                       await item.actorSystem.set(change: true, isPaused: false)
                                                   } else {
                                                       await item.actorSystem.set(change: true, isPaused: true)
                                                   }
                                },
                                UIAction.async(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                                    await item.actorSystem.stop()
                                    
                                    if let tabController: TabController = self.tabBarController as? TabController {
                                        tabController.item = nil
                                        
                                        tabController.selectedIndex = .gamesController
                                        tabController.switchEmulationController(with: NoEmulationController())
                                        tabController.switchSettingsSnapshot(for: .application)
                                    }
                                }
                            ])
                         ])
                    }
                }
             ])
            
            gamepadController.stickBoundary = .circle
            gamepadController.stickDeadZone = 0.05
            gamepadController.stickMinValue = -1
            gamepadController.stickMaxValue = 1
            gamepadController.stickTravel = 0.5
            gamepadController.setGameView(primaryView, on: .first)
        case .cytrus(let item):
            let primaryView = MTKView()
            let secondaryView = MTKView()
            if #available(iOS 26.0, *) {
                primaryView.clipsToBounds = true
                primaryView.cornerConfiguration = .corners(radius: .fixed(32))
                secondaryView.clipsToBounds = true
                secondaryView.cornerConfiguration = .corners(radius: .fixed(32))
            }
            
            gamepadController.menu = UIMenu(preferredElementSize: .medium, children: [
                UIDeferredMenuElement.uncached { completion in
                    Task {
                        completion([
                            UIAction.async(title: await item.actorSystem.paused ? "Resume" : "Pause",
                                           image: UIImage(systemName: await item.actorSystem.paused ? "play.fill" : "pause.fill")) { action in
                                               if await item.actorSystem.paused {
                                                   await item.actorSystem.set(change: true, isPaused: false)
                                               } else {
                                                   await item.actorSystem.set(change: true, isPaused: true)
                                               }
                                           },
                            UIAction.async(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                                await item.actorSystem.stop()
                                
                                if let tabController: TabController = self.tabBarController as? TabController {
                                    tabController.item = nil
                                    
                                    tabController.selectedIndex = .gamesController
                                    tabController.switchEmulationController(with: NoEmulationController())
                                    tabController.switchSettingsSnapshot(for: .application)
                                }
                            }
                         ])
                    }
                }
             ])
            
            gamepadController.stickBoundary = .circle
            gamepadController.stickDeadZone = 0.05
            gamepadController.stickMinValue = -1
            gamepadController.stickMaxValue = 1
            gamepadController.stickTravel = 0.5
            gamepadController.setGameView(primaryView, on: .first)
            gamepadController.setGameView(secondaryView, on: .second)
        case .durian(_):
            break
        case .fig(_):
            break
        case .grape(_):
            break
        case .guava(_):
            break
        case .kiwi(_):
            break
        case .lychee(_):
            break
        case .mandarine(let item):
            let primaryView = MTKView()
            if #available(iOS 26.0, *) {
                primaryView.clipsToBounds = true
                primaryView.cornerConfiguration = .corners(radius: .fixed(32))
            }
            
            gamepadController.menu = UIMenu(preferredElementSize: .medium, children: [
                UIDeferredMenuElement.uncached { completion in
                    Task {
                        completion([
                            UIAction.async(title: await item.actorSystem.paused ? "Resume" : "Pause",
                                           image: UIImage(systemName: await item.actorSystem.paused ? "play.fill" : "pause.fill")) { action in
                                               if await item.actorSystem.paused {
                                                   await item.actorSystem.set(change: true, isPaused: false)
                                               } else {
                                                   await item.actorSystem.set(change: true, isPaused: true)
                                               }
                                           },
                            UIAction.async(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                                await item.actorSystem.stop()
                                
                                if let tabController: TabController = self.tabBarController as? TabController {
                                    tabController.item = nil
                                    
                                    tabController.selectedIndex = .gamesController
                                    tabController.switchEmulationController(with: NoEmulationController())
                                    tabController.switchSettingsSnapshot(for: .application)
                                }
                            }
                         ])
                    }
                }
             ])
            
            gamepadController.stickBoundary = .circle
            gamepadController.stickDeadZone = 0.05
            gamepadController.stickMinValue = -1
            gamepadController.stickMaxValue = 1
            gamepadController.stickTravel = 0.5
            gamepadController.setGameView(primaryView, on: .first)
        case .mango(_):
            break
        case .plum(_):
            break
        case .soursop(_):
            break
        case .strawberry(let item):
            let primaryView = MTKView()
            if #available(iOS 26.0, *) {
                primaryView.clipsToBounds = true
                primaryView.cornerConfiguration = .corners(radius: .fixed(32))
            }
            
            gamepadController.menu = UIMenu(preferredElementSize: .medium, children: [
                UIDeferredMenuElement.uncached { completion in
                    completion([
                        UIAction(title: item.actorSystem.isPaused ? "Resume" : "Pause",
                                 image: UIImage(systemName: item.actorSystem.isPaused ? "play.fill" : "pause.fill")) { action in
                                     if item.actorSystem.isPaused {
                                         item.actorSystem.resume()
                                     } else {
                                         item.actorSystem.pause()
                                     }
                                 },
                        UIAction(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                            item.actorSystem.stop()
                            
                            if let tabController: TabController = self.tabBarController as? TabController {
                                tabController.item = nil
                                
                                tabController.selectedIndex = .gamesController
                                tabController.switchEmulationController(with: NoEmulationController())
                                tabController.switchSettingsSnapshot(for: .application)
                            }
                        }
                    ])
                }
             ])
            
            gamepadController.stickBoundary = .circle
            gamepadController.stickDeadZone = 0.05
            gamepadController.stickMinValue = -1
            gamepadController.stickMaxValue = 1
            gamepadController.stickTravel = 0.5
            gamepadController.setGameView(primaryView, on: .first)
        case .tomato(let item):
            let primaryView = UIImageView()
            if #available(iOS 26.0, *) {
                primaryView.clipsToBounds = true
                primaryView.cornerConfiguration = .corners(radius: .fixed(32))
            }
            
            gamepadController.menu = UIMenu(children: [
                UIDeferredMenuElement.uncached { completion in
                    let extraFeaturesPurchased: Bool = UserDefaults.standard.bool(forKey: "extraFeaturesPurchased")
                    let indexes: ClosedRange<Int> = 0...(extraFeaturesPurchased ? 7 : 2)
                    
                    Task {
                        completion([
                            UIMenu(options: .displayInline, preferredElementSize: .medium, children: [
                                UIMenu(title: "Load", image: UIImage(systemName: "square.and.arrow.up"), children: await indexes.asyncMap  { index in
                                    UIAction.async(title: "State \(index + 1)", attributes: await item.actorSystem.saveStateExists(for: index) ? [] : .disabled) { action in
                                        await item.actorSystem.saveStateLoad(for: index)
                                        self.notifySuccess()
                                    }
                                }.reversed()),
                                UIMenu(title: "Save", image: UIImage(systemName: "square.and.arrow.down"), children: await indexes.asyncMap { index in
                                    UIAction.async(title: "State \(index + 1)") { action in
                                        if await item.actorSystem.saveStateExists(for: index) {
                                            let alertController: UIAlertController = UIAlertController(title: "Overwrite Save State?",
                                                                                                       message: "A save state already exists for this slot. Are you sure you want to overwrite it?",
                                                                                                       preferredStyle: .alert)
                                            alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
                                            alertController.addAction(UIAlertAction(title: "Overwrite", style: .destructive) { action in
                                                Task {
                                                    await item.actorSystem.saveStateSave(for: index)
                                                    self.notifySuccess()
                                                }
                                            })
                                            self.present(alertController, animated: true)
                                        } else {
                                            await item.actorSystem.saveStateSave(for: index)
                                            self.notifySuccess()
                                        }
                                    }
                                }.reversed()),
                                UIMenu(title: "Delete", image: UIImage(systemName: "trash"), options: .destructive, children: await indexes.asyncMap { index in
                                    UIAction.async(title: "State \(index + 1)", attributes: await item.actorSystem.saveStateExists(for: index) ? .destructive : .disabled) { action in
                                        let alertController: UIAlertController = UIAlertController(title: "Delete Save State?",
                                                                                                   message: "Deleting this save state is destructive and cannot be undone",
                                                                                                   preferredStyle: .alert)
                                        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
                                        alertController.addAction(UIAlertAction(title: "Delete", style: .destructive) { action in
                                            _ = Task {
                                                try FileManager.default.removeItem(atPath: item.actorSystem.saveStatePath(for: index))
                                                self.notifySuccess()
                                            }
                                        })
                                        self.present(alertController, animated: true)
                                    }
                                }.reversed())
                            ]),
                            UIMenu(options: .displayInline, preferredElementSize: .medium, children: [
                                UIAction.async(title: await item.actorSystem.paused ? "Resume" : "Pause",
                                               image: UIImage(systemName: await item.actorSystem.paused ? "play.fill" : "pause.fill")) { action in
                                                   if await item.actorSystem.paused {
                                                       await item.actorSystem.set(change: true, isPaused: false)
                                                   } else {
                                                       await item.actorSystem.set(change: true, isPaused: true)
                                                   }
                                               },
                                UIAction.async(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                                    await item.actorSystem.stop()
                                    
                                    if let tabController: TabController = self.tabBarController as? TabController {
                                        tabController.item = nil
                                        
                                        tabController.selectedIndex = .gamesController
                                        tabController.switchEmulationController(with: NoEmulationController())
                                        tabController.switchSettingsSnapshot(for: .application)
                                    }
                                }
                            ])
                        ])
                    }
                }
            ])
            
            gamepadController.setGameView(primaryView, on: .first)
        }
        gamepadController.yMarginOffset = -10
        gamepadController.install(in: self)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        tabBarItem.badgeValue = nil
    }
    
    var running = false
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        switch libraryItem {
        case .apricot(let item):
            if !running, let screenView = gamepadController.gameContainerView.subviews.first as? MTKView,
               let gamepadView = gamepadController.secondGameContainerView.subviews.first as? MTKView {
                _ = Task {
                    do {
                        try item.actorSystem.setRenderingView(screenView)
                        try item.actorSystem.setGamePadView(gamepadView)
                        try await item.actorSystem.boot(item.game)
                        self.running  = true
                    } catch {
                        print(#file, #function, #line, error.localizedDescription)
                    }
                }
            }
        case .banana(let item):
            if !running, let screenView = gamepadController.gameContainerView.subviews.first as? MTKView {
                _ = Task {
                    item.actorSystem.renderView = screenView
                    item.actorSystem.boot(at: item.fileDetails.url)
                    self.running = true
                }
            }
        case .cherry(let item):
            if !running {
                _ = Task {
                    await item.actorSystem.setContext(context: Unmanaged.passUnretained(self).toOpaque())
                    await item.actorSystem.insertDisc(at: item.fileDetails.url)
                    item.actorSystem.videoBuffer { context, pointer, _ in
                        if let context, let pointer {
                            let controller = Unmanaged<GenericEmulationController>.fromOpaque(context).takeUnretainedValue()
                            if case .cherry(let item) = controller.libraryItem, let screenView = controller.gamepadController.gameContainerView.subviews.first as? UIImageView {
                                Task {
                                    if let cgImage = CGImage.from(rgba32: pointer, width: await item.actorSystem.framebufferWidth, height: await item.actorSystem.framebufferHeight) {
                                        screenView.image = UIImage(cgImage: cgImage)
                                    }
                                }
                            }
                        }
                    }
                    await item.actorSystem.start()
                    self.running = true
                }
            }
        case .cytrus(let item):
            if !running, let primaryScreenView = gamepadController.gameContainerView.subviews.first as? MTKView,
               let secondaryScreenView = gamepadController.secondGameContainerView.subviews.first as? MTKView {
                _ = Task {
                    if let primaryScreenLayer = primaryScreenView.layer as? CAMetalLayer,
                       let secondaryScreenLayer = secondaryScreenView.layer as? CAMetalLayer {
                        await item.actorSystem.set(layer: primaryScreenLayer, height: primaryScreenView.frame.height, width: primaryScreenView.frame.width, secondary: false)
                        await item.actorSystem.set(layer: secondaryScreenLayer, height: secondaryScreenView.frame.height, width: secondaryScreenView.frame.width, secondary: true)
                        await item.actorSystem.insertDisc(at: item.fileDetails.url)
                        await item.actorSystem.set(change: true, isRunning: true)
                        await item.actorSystem.start()
                        self.running  = true
                    }
                }
            }
        case .durian(_):
            break
        case .fig(_):
            break
        case .grape(_):
            break
        case .guava(_):
            break
        case .kiwi(_):
            break
        case .lychee(_):
            break
        case .mandarine(let item):
            if !running, let screenView = gamepadController.gameContainerView.subviews.first as? MTKView {
                _ = Task {
                    await item.actorSystem.insertDisc(at: item.fileDetails.url)
                    await item.actorSystem.start(screenView)
                    self.running = true
                }
            }
        case .mango(_):
            break
        case .plum(_):
            break
        case .soursop(_):
            break
        case .strawberry(let item):
            if !running, let screenView = gamepadController.gameContainerView.subviews.first as? MTKView {
                _ = Task {
                    do {
                        try item.actorSystem.setRenderView(screenView)
                        try item.actorSystem.boot(url: item.fileDetails.url)
                        self.running = true
                    } catch {
                        print(#file, #function, #line, error.localizedDescription)
                    }
                }
            }
        case .tomato(let item):
            if !running {
                _ = Task {
                    await item.actorSystem.setContext(context: Unmanaged.passUnretained(self).toOpaque())
                    await item.actorSystem.insertDisc(at: item.fileDetails.url)
                    item.actorSystem.videoBuffer { context, pointer, _ in
                        if let context, let pointer {
                            let controller = Unmanaged<GenericEmulationController>.fromOpaque(context).takeUnretainedValue()
                            if case .tomato(let item) = controller.libraryItem, let screenView = controller.gamepadController.gameContainerView.subviews.first as? UIImageView {
                                Task {
                                    if let cgImage = CGImage.from(rgba32: pointer, width: await item.actorSystem.framebufferWidth, height: await item.actorSystem.framebufferHeight) {
                                        screenView.image = UIImage(cgImage: cgImage)
                                    }
                                }
                            }
                        }
                    }
                    await item.actorSystem.start()
                    self.running = true
                }
            }
        }
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        coordinator.animate { context in
            if #available(iOS 18.0, *), let tabController = self.tabBarController as? TabController {
                tabController.setTabBarHidden(self.view.bounds.width > self.view.bounds.height, animated: true)
            }
        }
    }
}

extension GenericEmulationController : OnScreenGamepadDelegate {
    func gamepad(_ gamepad: OnScreenGamepadViewController, didPress button: GamepadButton) {
        switch libraryItem {
        case .apricot(let item):
            switch button {
            case .faceUp:
                item.actorSystem.input.setButton(.x, pressed: true, forPlayer: 0)
            case .faceLeft:
                item.actorSystem.input.setButton(.y, pressed: true, forPlayer: 0)
            case .faceDown:
                item.actorSystem.input.setButton(.b, pressed: true, forPlayer: 0)
            case .faceRight:
                item.actorSystem.input.setButton(.a, pressed: true, forPlayer: 0)
                
            case .dpadUp:
                item.actorSystem.input.setButton(.up, pressed: true, forPlayer: 0)
            case .dpadDown:
                item.actorSystem.input.setButton(.down, pressed: true, forPlayer: 0)
            case .dpadLeft:
                item.actorSystem.input.setButton(.left, pressed: true, forPlayer: 0)
            case .dpadRight:
                item.actorSystem.input.setButton(.right, pressed: true, forPlayer: 0)
                
            case .leftBumper:
                item.actorSystem.input.setButton(.l, pressed: true, forPlayer: 0)
            case .leftTrigger:
                item.actorSystem.input.setButton(.zl, pressed: true, forPlayer: 0)
            case .rightBumper:
                item.actorSystem.input.setButton(.r, pressed: true, forPlayer: 0)
            case .rightTrigger:
                item.actorSystem.input.setButton(.zr, pressed: true, forPlayer: 0)
                
            case .minus:
                item.actorSystem.input.setButton(.minus, pressed: true, forPlayer: 0)
            case .plus:
                item.actorSystem.input.setButton(.plus, pressed: true, forPlayer: 0)
            default:
                break
            }
        case .banana(let item):
            switch button {
            case .faceUp:
                item.actorSystem.setButtons(.triangle, pressed: true)
            case .faceLeft:
                item.actorSystem.setButtons(.square, pressed: true)
            case .faceDown:
                item.actorSystem.setButtons(.cross, pressed: true)
            case .faceRight:
                item.actorSystem.setButtons(.circle, pressed: true)
                
            case .dpadUp:
                item.actorSystem.setButtons(.up, pressed: true)
            case .dpadDown:
                item.actorSystem.setButtons(.down, pressed: true)
            case .dpadLeft:
                item.actorSystem.setButtons(.left, pressed: true)
            case .dpadRight:
                item.actorSystem.setButtons(.right, pressed: true)
                
            case .leftBumper:
                item.actorSystem.setButtons(.L, pressed: true)
            case .rightBumper:
                item.actorSystem.setButtons(.R, pressed: true)
                
            case .minus:
                item.actorSystem.setButtons(.select, pressed: true)
            case .plus:
                item.actorSystem.setButtons(.start, pressed: true)
            default:
                break
            }
        case .cherry(let item):
            switch button {
            case .dpadUp:
                item.actorSystem.press(button: .up)
            case .dpadDown:
                item.actorSystem.press(button: .down)
            case .dpadLeft:
                item.actorSystem.press(button: .left)
            case .dpadRight:
                item.actorSystem.press(button: .right)
                
            case .key0:
                item.actorSystem.press(button: .num0)
            case .key1:
                item.actorSystem.press(button: .num1)
            case .key2:
                item.actorSystem.press(button: .num2)
            case .key3:
                item.actorSystem.press(button: .num3)
            case .key4:
                item.actorSystem.press(button: .num4)
            case .key5:
                item.actorSystem.press(button: .num5)
            case .key6:
                item.actorSystem.press(button: .num6)
            case .key7:
                item.actorSystem.press(button: .num7)
            case .key8:
                item.actorSystem.press(button: .num8)
            case .key9:
                item.actorSystem.press(button: .num9)
            case .keyStar:
                item.actorSystem.press(button: .star)
            case .keyPound:
                item.actorSystem.press(button: .pound)
                
            case .faceLeft:
                item.actorSystem.press(button: .l)
            case .faceRight:
                item.actorSystem.press(button: .r)
            default:
                break
            }
        case .cytrus(let item):
            switch button {
            case .faceUp:
                item.actorSystem.press(button: .x)
            case .faceLeft:
                item.actorSystem.press(button: .y)
            case .faceDown:
                item.actorSystem.press(button: .b)
            case .faceRight:
                item.actorSystem.press(button: .a)
                
            case .dpadUp:
                item.actorSystem.press(button: .up)
            case .dpadDown:
                item.actorSystem.press(button: .down)
            case .dpadLeft:
                item.actorSystem.press(button: .left)
            case .dpadRight:
                item.actorSystem.press(button: .right)
                
            case .leftBumper:
                item.actorSystem.press(button: .leftTrigger)
            case .rightBumper:
                item.actorSystem.press(button: .rightTrigger)
                
            case .minus:
                item.actorSystem.press(button: .select)
            case .plus:
                item.actorSystem.press(button: .start)
            default:
                break
            }
        case .durian(_):
            break
        case .fig(_):
            break
        case .grape(_):
            break
        case .guava(_):
            break
        case .kiwi(_):
            break
        case .lychee(_):
            break
        case .mandarine(let item):
            switch button {
            case .faceUp:
                item.actorSystem.press(button: .triangle, index: 1)
            case .faceLeft:
                item.actorSystem.press(button: .square, index: 1)
            case .faceDown:
                item.actorSystem.press(button: .cross, index: 1)
            case .faceRight:
                item.actorSystem.press(button: .circle, index: 1)
                
            case .dpadUp:
                item.actorSystem.press(button: .up, index: 1)
            case .dpadDown:
                item.actorSystem.press(button: .down, index: 1)
            case .dpadLeft:
                item.actorSystem.press(button: .left, index: 1)
            case .dpadRight:
                item.actorSystem.press(button: .right, index: 1)
                
            case .leftBumper:
                item.actorSystem.press(button: .l1, index: 1)
            case .leftTrigger:
                item.actorSystem.press(button: .l2, index: 1)
            case .rightBumper:
                item.actorSystem.press(button: .r1, index: 1)
            case .rightTrigger:
                item.actorSystem.press(button: .r2, index: 1)
                
            case .minus:
                item.actorSystem.press(button: .select, index: 1)
            case .plus:
                item.actorSystem.press(button: .start, index: 1)
            default:
                break
            }
        case .mango(_):
            break
        case .plum(_):
            break
        case .soursop(_):
            break
        case .strawberry(let item):
            switch button {
            case .faceUp:
                item.actorSystem.setButton(.X, pressed: true)
            case .faceLeft:
                item.actorSystem.setButton(.Y, pressed: true)
            case .faceDown:
                item.actorSystem.setButton(.B, pressed: true)
            case .faceRight:
                item.actorSystem.setButton(.A, pressed: true)
                
            case .dpadUp:
                item.actorSystem.setButton(.up, pressed: true)
            case .dpadDown:
                item.actorSystem.setButton(.down, pressed: true)
            case .dpadLeft:
                item.actorSystem.setButton(.left, pressed: true)
            case .dpadRight:
                item.actorSystem.setButton(.right, pressed: true)
                
            case .leftBumper:
                item.actorSystem.setButton(.L, pressed: true)
            case .leftTrigger:
                item.actorSystem.setButton(.ZL, pressed: true)
            case .rightBumper:
                item.actorSystem.setButton(.R, pressed: true)
            case .rightTrigger:
                item.actorSystem.setButton(.ZR, pressed: true)
                
            case .minus:
                item.actorSystem.setButton(.minus, pressed: true)
            case .plus:
                item.actorSystem.setButton(.plus, pressed: true)
            default:
                break
            }
        case .tomato(let item):
            switch button {
            case .faceDown:
                item.actorSystem.press(button: .b)
            case .faceRight:
                item.actorSystem.press(button: .a)
                
            case .dpadUp:
                item.actorSystem.press(button: .up)
            case .dpadDown:
                item.actorSystem.press(button: .down)
            case .dpadLeft:
                item.actorSystem.press(button: .left)
            case .dpadRight:
                item.actorSystem.press(button: .right)
                
            case .leftBumper:
                item.actorSystem.press(button: .l)
            case .rightBumper:
                item.actorSystem.press(button: .r)
                
            case .minus:
                item.actorSystem.press(button: .select)
            case .plus:
                item.actorSystem.press(button: .start)
            default:
                break
            }
        }
    }
    
    func gamepad(_ gamepad: OnScreenGamepadViewController, didRelease button: GamepadButton) {
        switch libraryItem {
        case .apricot(let item):
            switch button {
            case .faceUp:
                item.actorSystem.input.setButton(.x, pressed: false, forPlayer: 0)
            case .faceLeft:
                item.actorSystem.input.setButton(.y, pressed: false, forPlayer: 0)
            case .faceDown:
                item.actorSystem.input.setButton(.b, pressed: false, forPlayer: 0)
            case .faceRight:
                item.actorSystem.input.setButton(.a, pressed: false, forPlayer: 0)
                
            case .dpadUp:
                item.actorSystem.input.setButton(.up, pressed: false, forPlayer: 0)
            case .dpadDown:
                item.actorSystem.input.setButton(.down, pressed: false, forPlayer: 0)
            case .dpadLeft:
                item.actorSystem.input.setButton(.left, pressed: false, forPlayer: 0)
            case .dpadRight:
                item.actorSystem.input.setButton(.right, pressed: false, forPlayer: 0)
                
            case .leftBumper:
                item.actorSystem.input.setButton(.l, pressed: false, forPlayer: 0)
            case .leftTrigger:
                item.actorSystem.input.setButton(.zl, pressed: false, forPlayer: 0)
            case .rightBumper:
                item.actorSystem.input.setButton(.r, pressed: false, forPlayer: 0)
            case .rightTrigger:
                item.actorSystem.input.setButton(.zr, pressed: false, forPlayer: 0)
                
            case .minus:
                item.actorSystem.input.setButton(.minus, pressed: false, forPlayer: 0)
            case .plus:
                item.actorSystem.input.setButton(.plus, pressed: false, forPlayer: 0)
            default:
                break
            }
        case .banana(let item):
            switch button {
            case .faceUp:
                item.actorSystem.setButtons(.triangle, pressed: false)
            case .faceLeft:
                item.actorSystem.setButtons(.square, pressed: false)
            case .faceDown:
                item.actorSystem.setButtons(.cross, pressed: false)
            case .faceRight:
                item.actorSystem.setButtons(.circle, pressed: false)
                
            case .dpadUp:
                item.actorSystem.setButtons(.up, pressed: false)
            case .dpadDown:
                item.actorSystem.setButtons(.down, pressed: false)
            case .dpadLeft:
                item.actorSystem.setButtons(.left, pressed: false)
            case .dpadRight:
                item.actorSystem.setButtons(.right, pressed: false)
                
            case .leftBumper:
                item.actorSystem.setButtons(.L, pressed: false)
            case .rightBumper:
                item.actorSystem.setButtons(.R, pressed: false)
                
            case .minus:
                item.actorSystem.setButtons(.select, pressed: false)
            case .plus:
                item.actorSystem.setButtons(.start, pressed: false)
            default:
                break
            }
        case .cherry(let item):
            switch button {
            case .dpadUp:
                item.actorSystem.release(button: .up)
            case .dpadDown:
                item.actorSystem.release(button: .down)
            case .dpadLeft:
                item.actorSystem.release(button: .left)
            case .dpadRight:
                item.actorSystem.release(button: .right)
                
            case .key0:
                item.actorSystem.release(button: .num0)
            case .key1:
                item.actorSystem.release(button: .num1)
            case .key2:
                item.actorSystem.release(button: .num2)
            case .key3:
                item.actorSystem.release(button: .num3)
            case .key4:
                item.actorSystem.release(button: .num4)
            case .key5:
                item.actorSystem.release(button: .num5)
            case .key6:
                item.actorSystem.release(button: .num6)
            case .key7:
                item.actorSystem.release(button: .num7)
            case .key8:
                item.actorSystem.release(button: .num8)
            case .key9:
                item.actorSystem.release(button: .num9)
            case .keyStar:
                item.actorSystem.release(button: .star)
            case .keyPound:
                item.actorSystem.release(button: .pound)
                
            case .faceLeft:
                item.actorSystem.release(button: .l)
            case .faceRight:
                item.actorSystem.release(button: .r)
            default:
                break
            }
        case .cytrus(let item):
            switch button {
            case .faceUp:
                item.actorSystem.release(button: .x)
            case .faceLeft:
                item.actorSystem.release(button: .y)
            case .faceDown:
                item.actorSystem.release(button: .b)
            case .faceRight:
                item.actorSystem.release(button: .a)
                
            case .dpadUp:
                item.actorSystem.release(button: .up)
            case .dpadDown:
                item.actorSystem.release(button: .down)
            case .dpadLeft:
                item.actorSystem.release(button: .left)
            case .dpadRight:
                item.actorSystem.release(button: .right)
                
            case .leftBumper:
                item.actorSystem.release(button: .zl)
            case .rightBumper:
                item.actorSystem.release(button: .zr)
                
            case .minus:
                item.actorSystem.release(button: .select)
            case .plus:
                item.actorSystem.release(button: .start)
            default:
                break
            }
        case .durian(_):
            break
        case .fig(_):
            break
        case .grape(_):
            break
        case .guava(_):
            break
        case .kiwi(_):
            break
        case .lychee(_):
            break
        case .mandarine(let item):
            switch button {
            case .faceUp:
                item.actorSystem.release(button: .triangle, index: 1)
            case .faceLeft:
                item.actorSystem.release(button: .square, index: 1)
            case .faceDown:
                item.actorSystem.release(button: .cross, index: 1)
            case .faceRight:
                item.actorSystem.release(button: .circle, index: 1)
                
            case .dpadUp:
                item.actorSystem.release(button: .up, index: 1)
            case .dpadDown:
                item.actorSystem.release(button: .down, index: 1)
            case .dpadLeft:
                item.actorSystem.release(button: .left, index: 1)
            case .dpadRight:
                item.actorSystem.release(button: .right, index: 1)
                
            case .leftBumper:
                item.actorSystem.release(button: .l1, index: 1)
            case .leftTrigger:
                item.actorSystem.release(button: .l2, index: 1)
            case .rightBumper:
                item.actorSystem.release(button: .r1, index: 1)
            case .rightTrigger:
                item.actorSystem.release(button: .r2, index: 1)
                
            case .minus:
                item.actorSystem.release(button: .select, index: 1)
            case .plus:
                item.actorSystem.release(button: .start, index: 1)
            default:
                break
            }
        case .mango(_):
            break
        case .plum(_):
            break
        case .soursop(_):
            break
        case .strawberry(let item):
            switch button {
            case .faceUp:
                item.actorSystem.setButton(.X, pressed: false)
            case .faceLeft:
                item.actorSystem.setButton(.Y, pressed: false)
            case .faceDown:
                item.actorSystem.setButton(.B, pressed: false)
            case .faceRight:
                item.actorSystem.setButton(.A, pressed: false)
                
            case .dpadUp:
                item.actorSystem.setButton(.up, pressed: false)
            case .dpadDown:
                item.actorSystem.setButton(.down, pressed: false)
            case .dpadLeft:
                item.actorSystem.setButton(.left, pressed: false)
            case .dpadRight:
                item.actorSystem.setButton(.right, pressed: false)
                
            case .leftBumper:
                item.actorSystem.setButton(.L, pressed: false)
            case .leftTrigger:
                item.actorSystem.setButton(.ZL, pressed: false)
            case .rightBumper:
                item.actorSystem.setButton(.R, pressed: false)
            case .rightTrigger:
                item.actorSystem.setButton(.ZR, pressed: false)
                
            case .minus:
                item.actorSystem.setButton(.minus, pressed: false)
            case .plus:
                item.actorSystem.setButton(.plus, pressed: false)
            default:
                break
            }
        case .tomato(let item):
            switch button {
            case .faceDown:
                item.actorSystem.release(button: .b)
            case .faceRight:
                item.actorSystem.release(button: .a)
                
            case .dpadUp:
                item.actorSystem.release(button: .up)
            case .dpadDown:
                item.actorSystem.release(button: .down)
            case .dpadLeft:
                item.actorSystem.release(button: .left)
            case .dpadRight:
                item.actorSystem.release(button: .right)
                
            case .leftBumper:
                item.actorSystem.release(button: .l)
            case .rightBumper:
                item.actorSystem.release(button: .r)
                
            case .minus:
                item.actorSystem.release(button: .select)
            case .plus:
                item.actorSystem.release(button: .start)
            default:
                break
            }
        }
    }
    
    
    func gamepad(_ gamepad: OnScreenGamepadViewController, didMove stick: GamepadStick, to value: CGVector) {
        switch libraryItem {
        case .apricot(let item):
            switch stick {
            case .left:
                item.actorSystem.input.setStick(.left,
                                                x: Float(value.dx),
                                                y: Float(value.dy),
                                                forPlayer: 0)
            case .right:
                item.actorSystem.input.setStick(.right,
                                                x: Float(value.dx),
                                                y: Float(value.dy),
                                                forPlayer: 0)
            }
        case .banana(let item):
            switch stick {
            case .left:
                item.actorSystem.setAnalogStick(x: Float(value.dx), y: Float(value.dy))
            case .right:
                break
            }
        case .cherry(_):
            break
        case .cytrus(let item):
            switch stick {
            case .left:
                item.actorSystem.moveThumbstick(with: CytrusButton.circlePad.int32, x: Float(value.dx), y: Float(value.dy))
            case .right:
                item.actorSystem.moveThumbstick(with: CytrusButton.cStick.int32, x: Float(value.dx), y: Float(value.dy))
            }
        case .durian(_):
            break
        case .fig(_):
            break
        case .grape(_):
            break
        case .guava(_):
            break
        case .kiwi(_):
            break
        case .lychee(_):
            break
        case .mandarine(let item):
            let state = gamepad.normalizedState
            let position = stick == .left ? state.leftStick : state.rightStick
            
            func amount(_ axis: CGFloat) -> UInt8 {
                UInt8(min(max((axis * 127).rounded(), 0), 127))
            }
            
            switch stick {
            case .left:
                item.actorSystem.drag(thumbstick: "l_up", value: amount(position.dy))
                item.actorSystem.drag(thumbstick: "l_down", value: amount(-position.dy))
                item.actorSystem.drag(thumbstick: "l_left", value: amount(-position.dx))
                item.actorSystem.drag(thumbstick: "l_right", value: amount(position.dx))
            case .right:
                item.actorSystem.drag(thumbstick: "r_up", value: amount(position.dy))
                item.actorSystem.drag(thumbstick: "r_down", value: amount(-position.dy))
                item.actorSystem.drag(thumbstick: "r_left", value: amount(-position.dx))
                item.actorSystem.drag(thumbstick: "r_right", value: amount(position.dx))
            }
        case .mango(_):
            break
        case .plum(_):
            break
        case .soursop(_):
            break
        case .strawberry(let item):
            switch stick {
            case .left:
                item.actorSystem.setStick(.left, x: Float(value.dx), y: Float(value.dy))
            case .right:
                item.actorSystem.setStick(.right, x: Float(value.dx), y: Float(value.dy))
            }
        case .tomato(_):
            break
        }
    }
    
    
    func gamepad(_ gamepad: OnScreenGamepadViewController, didChangeCustomizing isCustomizing: Bool) {
        
    }
}
