//
//  GuavaController.swift
//  Folium
//
//  Created by Jarrod Norwell on 9/12/2026.
//

import ConstraintKit
import ExtensionsKit
import FontKit
import UIKit

import Guava

class GuavaController : ControlsController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        stackView = UIStackView()
        guard let stackView: UIStackView else {
            return
        }
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.alignment = .center
        stackView.axis = .horizontal
        stackView.clipsToBounds = false
        stackView.distribution = .equalSpacing
        stackView.spacing = 20
        view.addSubview(stackView)
        
        // var settingsConfiguration: UIButton.Configuration = UIButton.Configuration.glass()
        // settingsConfiguration.buttonSize = .medium
        // settingsConfiguration.cornerStyle = .capsule
        // settingsConfiguration.image = UIImage(systemName: "ellipsis")?
        //     .applyingSymbolConfiguration(UIImage.SymbolConfiguration(scale: .medium))
        
        let settingsConfiguration: UIButton.Configuration = .configuration(.medium, .capsule, UIImage(systemName: "ellipsis"), nil, .medium)
        settingsButton = .button(with: settingsConfiguration,
                                 actions: ({ _ in }, { _ in }), UIMenu(children: [
                                    UIDeferredMenuElement.uncached { completion in
                                        guard let guavaGame: GuavaGame = self.game as? GuavaGame else {
                                            completion([])
                                            return
                                        }
                                        
                                        let extraFeaturesPurchased: Bool = UserDefaults.standard.bool(forKey: "extraFeaturesPurchased")
                                        let indexes: ClosedRange<Int> = 0...(extraFeaturesPurchased ? 4 : 2)
                                        
                                        Task {
                                            completion([
                                                UIMenu(options: .displayInline, preferredElementSize: .medium, children: [
                                                    UIMenu(title: "Load", image: UIImage(systemName: "square.and.arrow.up"), children: await indexes.asyncMap  { index in
                                                        UIAction.async(title: "State \(index + 1)", attributes: await guavaGame.guavaSystem.saveStateExists(for: index) ? [] : .disabled) { action in
                                                            await guavaGame.guavaSystem.saveStateLoad(for: index)
                                                            self.notifySuccess()
                                                        }
                                                    }.reversed()),
                                                    UIMenu(title: "Save", image: UIImage(systemName: "square.and.arrow.down"), children: await indexes.asyncMap { index in
                                                        UIAction.async(title: "State \(index + 1)") { action in
                                                            if await guavaGame.guavaSystem.saveStateExists(for: index) {
                                                                let alertController: UIAlertController = UIAlertController(title: "Overwrite Save State?",
                                                                                                                           message: "A save state already exists for this slot. Are you sure you want to overwrite it?",
                                                                                                                           preferredStyle: .alert)
                                                                alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
                                                                alertController.addAction(UIAlertAction(title: "Overwrite", style: .destructive) { action in
                                                                    Task {
                                                                        await guavaGame.guavaSystem.saveStateSave(for: index)
                                                                        self.notifySuccess()
                                                                    }
                                                                })
                                                                self.present(alertController, animated: true)
                                                            } else {
                                                                await guavaGame.guavaSystem.saveStateSave(for: index)
                                                                self.notifySuccess()
                                                            }
                                                        }
                                                    }.reversed()),
                                                    UIMenu(title: "Delete", image: UIImage(systemName: "trash"), options: .destructive, children: await indexes.asyncMap { index in
                                                        UIAction.async(title: "State \(index + 1)", attributes: await guavaGame.guavaSystem.saveStateExists(for: index) ? .destructive : .disabled) { action in
                                                            let alertController: UIAlertController = UIAlertController(title: "Delete Save State?",
                                                                                                                       message: "Deleting this save state is destructive and cannot be undone",
                                                                                                                       preferredStyle: .alert)
                                                            alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
                                                            alertController.addAction(UIAlertAction(title: "Delete", style: .destructive) { action in
                                                                _ = Task {
                                                                    try FileManager.default.removeItem(atPath: guavaGame.guavaSystem.saveStatePath(for: index))
                                                                    self.notifySuccess()
                                                                }
                                                            })
                                                            self.present(alertController, animated: true)
                                                        }
                                                    }.reversed())
                                                ]),
                                                UIMenu(options: .displayInline, preferredElementSize: .medium, children: [
                                                    UIAction.async(title: await guavaGame.guavaSystem.paused ? "Resume" : "Pause",
                                                                   image: UIImage(systemName: await guavaGame.guavaSystem.paused ? "play.fill" : "pause.fill")) { action in
                                                                       if await guavaGame.guavaSystem.paused {
                                                                           await guavaGame.guavaSystem.set(change: true, isPaused: false)
                                                                       } else {
                                                                           await guavaGame.guavaSystem.set(change: true, isPaused: true)
                                                                       }
                                                    },
                                                    UIAction.async(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                                                        await guavaGame.guavaSystem.stop()
                                                        
                                                        self.game = nil
                                                        
                                                        if let tabController: TabController = self.tabBarController as? TabController {
                                                            tabController.game = nil
                                                            
                                                            tabController.selectedIndex = .gamesController
                                                            tabController.switchEmulationController(with: NoEmulationController())
                                                            tabController.switchSettingsSnapshot(for: .application)
                                                        }
                                                    }
                                                ])
                                             ])
                                        }
                                    }
                                 ]))
        guard let settingsButton else {
            return
        }
        
        // var selectConfiguration: UIButton.Configuration = UIButton.Configuration.glass()
        // selectConfiguration.buttonSize = .medium
        // selectConfiguration.cornerStyle = .capsule
        // selectConfiguration.image = UIImage(systemName: "minus")?
        //     .applyingSymbolConfiguration(UIImage.SymbolConfiguration(scale: .medium))
        
        let selectConfiguration: UIButton.Configuration = .configuration(.medium, .capsule, UIImage(systemName: "minus"), nil, .medium)
        selectButton = .button(with: selectConfiguration, actions: ({ action in
            if let game: GuavaGame = self.game as? GuavaGame {
                // await game.guavaSystem.set(soundVolume: game.guavaSystem.soundVolume.next)
            }
            
            if let button: UIButton = action.sender as? UIButton {
                button.updateConfiguration()
            }
            
            self.press(button: .select)
        }, { _ in
            self.release(button: .select)
        }))
        guard let selectButton else {
            return
        }
        selectButton.configurationUpdateHandler = { button in
            guard let game: GuavaGame = self.game as? GuavaGame,
                  var configuration: UIButton.Configuration = button.configuration else {
                return
            }
            
            Task {
                // configuration.image = await game.guavaSystem.soundVolume.image?
                //     .applyingSymbolConfiguration(UIImage.SymbolConfiguration(scale: .medium))
                button.configuration = configuration
            }
        }
        
        // var startConfiguration: UIButton.Configuration = UIButton.Configuration.glass()
        // startConfiguration.buttonSize = .medium
        // startConfiguration.cornerStyle = .capsule
        // startConfiguration.image = UIImage(systemName: "plus")?
        //     .applyingSymbolConfiguration(UIImage.SymbolConfiguration(scale: .medium))
        
        let startConfiguration: UIButton.Configuration = .configuration(.medium, .capsule, UIImage(systemName: "figure.run"), nil, .medium)
        startButton = .button(with: startConfiguration, actions: ({ _ in
            self.press(button: .run)
        }, { _ in
            self.release(button: .run)
        }))
        guard let startButton else {
            return
        }
        
        let upConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "chevron.up"), nil, .large)
        upButton = .button(with: upConfiguration, actions: ({ _ in
            self.press(button: .up)
        }, { _ in
            self.release(button: .up)
        }))
        guard let upButton else {
            return
        }
        view.addSubview(upButton)
        
        let downConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "chevron.down"), nil, .large)
        downButton = .button(with: downConfiguration, actions: ({ _ in
            self.press(button: .down)
        }, { _ in
            self.release(button: .down)
        }))
        guard let downButton else {
            return
        }
        view.addSubview(downButton)
        
        let leftConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "chevron.left"), nil, .large)
        leftButton = .button(with: leftConfiguration, actions: ({ _ in
            self.press(button: .left)
        }, { _ in
            self.release(button: .left)
        }))
        guard let leftButton else {
            return
        }
        view.addSubview(leftButton)
        
        let rightConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "chevron.right"), nil, .large)
        rightButton = .button(with: rightConfiguration, actions: ({ _ in
            self.press(button: .right)
        }, { _ in
            self.release(button: .right)
        }))
        guard let rightButton else {
            return
        }
        view.addSubview(rightButton)
        
        let southConfiguration: UIButton.Configuration = .configuration(.large, .capsule, nil, "ii", .large)
        southButton = .button(with: southConfiguration, actions: ({ _ in
            self.press(button: .ii)
        }, { _ in
            self.release(button: .ii)
        }))
        guard let southButton else {
            return
        }
        view.addSubview(southButton)
        
        let eastConfiguration: UIButton.Configuration = .configuration(.large, .capsule, nil, "i", .large)
        eastButton = .button(with: eastConfiguration, actions: ({ _ in
            self.press(button: .i)
        }, { _ in
            self.release(button: .i)
        }))
        guard let eastButton else {
            return
        }
        view.addSubview(eastButton)
        
        stackView.addArrangedSubview(selectButton)
        stackView.addArrangedSubview(settingsButton)
        stackView.addArrangedSubview(startButton)
        
        switch system {
        case .guava:
            configureConstraintsForGuava()
            reconfigureConstraintsForGuava()
        default:
            break
        }
        configureCommonConstraints()
        
        let isPad: Bool = traitCollection.userInterfaceIdiom == .pad
#if targetEnvironment(simulator)
        view.addConstraints(isPad ? constraints.pad.portrait : constraints.phone.portrait)
#else
        
        if view.bounds.height > view.bounds.width {
            view.addConstraints(isPad ? constraints.pad.portrait : constraints.phone.portrait)
        } else {
            view.addConstraints(isPad ? constraints.pad.landscape : constraints.phone.landscape)
        }
#endif
        view.addConstraints(commonConstraints)
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        guard let guavaGame: GuavaGame = game as? GuavaGame else {
            return
        }
        
        _ = Task {
            if await guavaGame.guavaSystem.running {
                return
            }
            
            await guavaGame.guavaSystem.insertDisc(at: guavaGame.details.fileURL)
            
            await guavaGame.guavaSystem.set(change: true, isRunning: true)
            
            await guavaGame.guavaSystem.setContext(context: Unmanaged.passUnretained(self).toOpaque())
            
            guavaGame.guavaSystem.audioBuffer { context, pointer, samples in
                guard let context: UnsafeMutableRawPointer, let pointer: UnsafeMutablePointer<UInt32> else {
                    return
                }
                
                let viewController: GuavaController = Unmanaged<GuavaController>.fromOpaque(context).takeUnretainedValue()
            }
            
            guavaGame.guavaSystem.videoBuffer { context, pointer, _ in
                guard let context, let pointer else {
                    return
                }
                
                let viewController: GuavaController = Unmanaged<GuavaController>.fromOpaque(context).takeUnretainedValue()
                
                guard let imageView: UIImageView = viewController.primaryRenderingView as? UIImageView,
                      let secondaryImageView: UIImageView = viewController.primaryBackgroundRenderingView as? UIImageView,
                      let game: GuavaGame = viewController.game as? GuavaGame else {
                    return
                }
                
                Task { @MainActor in
                    let height: Int32 = await game.guavaSystem.framebufferHeight
                    let width: Int32 = await game.guavaSystem.framebufferWidth
                    
                    print(height, width, "running")
                    let cgImage: CGImage? = CGImage.from(rgba32: pointer, width: width, height: height)
                    
                    guard let cgImage: CGImage else {
                        return
                    }
                    
                    // viewController.send(frame: pointer)
                    imageView.image = UIImage(cgImage: cgImage)
                    secondaryImageView.image = imageView.image
                }
            }
            
            await guavaGame.guavaSystem.start()
        }
    }
    
    func press(button: GuavaButton) {
        guard let guavaGame: GuavaGame = game as? GuavaGame else {
            return
        }
        
        press(button: button, using: guavaGame.guavaSystem)
    }
    
    func release(button: GuavaButton) {
        guard let guavaGame: GuavaGame = game as? GuavaGame else {
            return
        }
        
        release(button: button, using: guavaGame.guavaSystem)
    }
    
    override func applicationStateDidChange(_ applicationState: ApplicationState) async {
        guard let guavaGame: GuavaGame = game as? GuavaGame else {
            return
        }
        
        switch applicationState {
        case .backgrounded,
                .disconnected:
            await guavaGame.guavaSystem.set(change: true, isPaused: true)
        case .foregrounded:
            if UserDefaults.standard.bool(forKey: "folium.autoResumeOnForeground") {
                await guavaGame.guavaSystem.set(change: true, isPaused: false)
            }
        }
    }
}

extension GuavaController {
    func reconfigureConstraintsForGuava() {
        guard let stackView: UIStackView,
              let selectButton: UIButton, let startButton: UIButton,
              let upButton: UIButton, let downButton: UIButton, let leftButton: UIButton, let rightButton: UIButton,
              let southButton: UIButton, let eastButton: UIButton else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                southButton.bottom.constraint(equalTo: startButton.salg.top),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                southButton.width.constraint(equalTo: southButton.salg.height),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                eastButton.width.constraint(equalTo: eastButton.salg.height),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: selectButton.salg.top),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                stackView.bottom.constraint(equalTo: view.salg.bottom, constant: -20.0),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                southButton.bottom.constraint(equalTo: stackView.salg.bottom),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                southButton.width.constraint(equalTo: southButton.salg.height),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                eastButton.width.constraint(equalTo: eastButton.salg.height),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: stackView.salg.bottom),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                stackView.bottom.constraint(equalTo: view.salg.bottom, constant: -20.0),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                southButton.bottom.constraint(equalTo: startButton.salg.top),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                southButton.width.constraint(equalTo: southButton.salg.height),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                eastButton.width.constraint(equalTo: eastButton.salg.height),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: selectButton.salg.top),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                stackView.bottom.constraint(equalTo: view.salg.bottom, constant: -20.0),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                southButton.bottom.constraint(equalTo: stackView.salg.bottom),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                southButton.width.constraint(equalTo: southButton.salg.height),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                eastButton.width.constraint(equalTo: eastButton.salg.height),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: stackView.salg.bottom),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                stackView.bottom.constraint(equalTo: view.salg.bottom,constant: -20.0),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
        }
    }
}
