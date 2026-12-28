//
//  BananaController.swift
//  Folium
//
//  Created by Jarrod Norwell on 25/12/2026.
//

import CxxStdlib
import ConstraintKit
import ExtensionsKit
import MetalKit
import UIKit

import PPSSPPKit

final class BananaController : ControlsController {
    override func viewDidLoad() {
        super.viewDidLoad()
        
        stackView = UIStackView()
        guard let stackView: UIStackView else {
            return
        }
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.alignment = .center
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.spacing = 20.0
        view.addSubview(stackView)
        
        // var settingsConfiguration: UIButton.Configuration = UIButton.Configuration.glass()
        // settingsConfiguration.buttonSize = .medium
        // settingsConfiguration.cornerStyle = .capsule
        // settingsConfiguration.image = UIImage(systemName: "ellipsis")?
        //     .applyingSymbolConfiguration(UIImage.SymbolConfiguration(scale: .medium))
        
        let settingsConfiguration: UIButton.Configuration = .configuration(.medium, .capsule, UIImage(systemName: "ellipsis"), nil, .medium)
        settingsButton = .button(with: settingsConfiguration,
                                 actions: ({ _ in }, { _ in }), UIMenu(preferredElementSize: .medium, children: [
                                    UIDeferredMenuElement.uncached { completion in
                                        guard case .banana(let item) = self.item else {
                                            completion([])
                                            return
                                        }
                                        
                                        completion([
                                            UIAction.async(title: "Stop & Exit", image: UIImage(systemName: "stop.fill"), attributes: .destructive) { action in
                                                await item.actorSystem.stop()
                                                
                                                self.item = nil
                                                
                                                if let tabController: TabController = self.tabBarController as? TabController {
                                                    tabController.item = nil
                                                    
                                                    tabController.selectedIndex = .gamesController
                                                    tabController.switchEmulationController(with: NoEmulationController())
                                                    tabController.switchSettingsSnapshot(for: .application)
                                                }
                                            }
                                         ])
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
        selectButton = .button(with: selectConfiguration, actions: ({ _ in
            self.press(button: .select)
        }, { _ in
            self.release(button: .select)
        }))
        guard let selectButton else {
            return
        }
        
        // var startConfiguration: UIButton.Configuration = UIButton.Configuration.glass()
        // startConfiguration.buttonSize = .medium
        // startConfiguration.cornerStyle = .capsule
        // startConfiguration.image = UIImage(systemName: "plus")?
        //     .applyingSymbolConfiguration(UIImage.SymbolConfiguration(scale: .medium))
        
        let startConfiguration: UIButton.Configuration = .configuration(.medium, .capsule, UIImage(systemName: "plus"), nil, .medium)
        startButton = .button(with: startConfiguration, actions: ({ _ in
            self.press(button: .start)
        }, { _ in
            self.release(button: .start)
        }))
        guard let startButton else {
            return
        }
        
        func sdlAxisValue(_ value: Float) -> Int16 {
            Int16(clamping: Int(value.rounded()))
        }
        
        leftThumbstickView = ThumbstickView(minValue: -1, maxValue: 1)
        guard let leftThumbstickView else {
            return
        }
        leftThumbstickView.translatesAutoresizingMaskIntoConstraints = false
        leftThumbstickView.boundary = .square
        leftThumbstickView.travel = 0.5
        leftThumbstickView.didClick = {
            
        }
        leftThumbstickView.didUnclick = {
            
        }
        leftThumbstickView.didDrag = { point in
            guard case .banana(let item) = self.item else {
                return
            }
            
            item.actorSystem.setAnalogStick(x: point.x, y: point.y)
        }
        leftThumbstickView.didUndrag = {
            guard case .banana(let item) = self.item else {
                return
            }
            
            item.actorSystem.setAnalogStick(x: 0, y: 0)
        }
        view.addSubview(leftThumbstickView)
        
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
        
        let southConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "xmark"), nil, .large, .systemBlue)
        southButton = .button(with: southConfiguration, actions: ({ _ in
            self.press(button: .cross)
        }, { _ in
            self.release(button: .cross)
        }))
        guard let southButton else {
            return
        }
        view.addSubview(southButton)
        
        let eastConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "circle"), nil, .large, .systemOrange)
        eastButton = .button(with: eastConfiguration, actions: ({ _ in
            self.press(button: .circle)
        }, { _ in
            self.release(button: .circle)
        }))
        guard let eastButton else {
            return
        }
        view.addSubview(eastButton)
        
        let northConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "triangle"), nil, .large, .systemGreen)
        northButton = .button(with: northConfiguration, actions: ({ _ in
            self.press(button: .triangle)
        }, { _ in
            self.release(button: .triangle)
        }))
        guard let northButton else {
            return
        }
        view.addSubview(northButton)
        
        let westConfiguration: UIButton.Configuration = .configuration(.large, .capsule, UIImage(systemName: "square"), nil, .large, .systemPink)
        westButton = .button(with: westConfiguration, actions: ({ _ in
            self.press(button: .square)
        }, { _ in
            self.release(button: .square)
        }))
        guard let westButton else {
            return
        }
        view.addSubview(westButton)
        
        let l1Configuration: UIButton.Configuration = .configuration(.large, .capsule, nil, "L", .large)
        l1Button = .button(with: l1Configuration, actions: ({ _ in
            self.press(button: .L)
        }, { _ in
            self.release(button: .L)
        }))
        guard let l1Button else {
            return
        }
        view.addSubview(l1Button)
        
        let l2Configuration: UIButton.Configuration = .configuration(.large, .capsule, nil, "L+R", .large)
        l2Button = .button(with: l2Configuration, actions: ({ _ in
            self.press(button: .L)
            self.press(button: .R)
        }, { _ in
            self.release(button: .L)
            self.release(button: .R)
        }))
        guard let l2Button else {
            return
        }
        view.addSubview(l2Button)
        
        let r1Configuration: UIButton.Configuration = .configuration(.large, .capsule, nil, "R", .large)
        r1Button = .button(with: r1Configuration, actions: ({ _ in
            self.press(button: .R)
        }, { _ in
            self.release(button: .R)
        }))
        guard let r1Button else {
            return
        }
        view.addSubview(r1Button)
        
        let r2Configuration: UIButton.Configuration = .configuration(.large, .capsule, nil, "L+R", .large)
        r2Button = .button(with: r2Configuration, actions: ({ _ in
            self.press(button: .L)
            self.press(button: .R)
        }, { _ in
            self.release(button: .L)
            self.release(button: .R)
        }))
        guard let r2Button else {
            return
        }
        view.addSubview(r2Button)
        
        stackView.addArrangedSubview(selectButton)
        stackView.addArrangedSubview(settingsButton)
        stackView.addArrangedSubview(startButton)
        
        switch system {
        case .banana:
            configureConstraintsForBanana()
            reconfigureConstraintsForBanana()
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
    
    var running: Bool = false
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard case .banana(let item) = self.item else {
            return
        }
        
        guard !running, let renderingView = primaryRenderingView as? MTKView else {
            return
        }
        
        let width = renderingView.bounds.width
        let height = renderingView.bounds.height
        
        guard width > 0, height > 0 else {
            return
        }
        
        running = true
        
        onMainThread {
            item.actorSystem.renderView = renderingView
            item.actorSystem.boot(at: item.fileDetails.url)
        }
    }
    
    func press(button: PSPButtons) {
        guard case .banana(let item) = self.item else {
            return
        }
        
        item.actorSystem.setButtons(button, pressed: true)
    }
    
    func release(button: PSPButtons) {
        guard case .banana(let item) = self.item else {
            return
        }
        
        item.actorSystem.setButtons(button, pressed: false)
    }
}

extension BananaController {
    func reconfigureConstraintsForBanana() {
        guard let stackView: UIStackView,
              let selectButton: UIButton, let startButton: UIButton,
              let leftThumbstickView: ThumbstickView,
              let upButton: UIButton, let downButton: UIButton, let leftButton: UIButton, let rightButton: UIButton,
              let southButton: UIButton, let eastButton: UIButton, let northButton: UIButton, let westButton: UIButton,
              let l1Button: UIButton, let r1Button: UIButton, let l2Button: UIButton, let r2Button: UIButton else {
            return
        }
        
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                southButton.bottom.constraint(equalTo: startButton.salg.top),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                
                northButton.bottom.constraint(equalTo: eastButton.salg.top),
                northButton.right.constraint(equalTo: eastButton.salg.left),
                
                westButton.bottom.constraint(equalTo: southButton.salg.top),
                westButton.right.constraint(equalTo: southButton.salg.left),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: selectButton.salg.top),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                leftThumbstickView.top.constraint(equalTo: upButton.salg.top),
                leftThumbstickView.left.constraint(equalTo: leftButton.salg.left),
                leftThumbstickView.bottom.constraint(equalTo: downButton.salg.bottom),
                leftThumbstickView.right.constraint(equalTo: rightButton.salg.right),
                
                l1Button.left.constraint(equalTo: view.salg.left, constant: 20.0),
                l1Button.bottom.constraint(equalTo: upButton.salg.top, constant: -20.0),
                l1Button.width.constraint(equalTo: l1Button.salg.height, multiplier: 3.0 / 2.0),
                
                l2Button.left.constraint(equalTo: l1Button.salg.right, constant: 20.0),
                l2Button.centerY.constraint(equalTo: l1Button.salg.centerY),
                l2Button.width.constraint(equalTo: l2Button.salg.height, multiplier: 3.0 / 2.0),
                
                r1Button.right.constraint(equalTo: view.salg.right, constant: -20.0),
                r1Button.bottom.constraint(equalTo: upButton.salg.top, constant: -20.0),
                r1Button.width.constraint(equalTo: r1Button.salg.height, multiplier: 3.0 / 2.0),
                
                r2Button.right.constraint(equalTo: r1Button.salg.left, constant: -20.0),
                r2Button.centerY.constraint(equalTo: r1Button.salg.centerY),
                r2Button.width.constraint(equalTo: r2Button.salg.height, multiplier: 3.0 / 2.0),
                
                stackView.bottom.constraint(equalTo: view.salg.bottom, constant: -20.0),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                southButton.bottom.constraint(equalTo: stackView.salg.bottom),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                
                northButton.bottom.constraint(equalTo: eastButton.salg.top),
                northButton.right.constraint(equalTo: eastButton.salg.left),
                
                westButton.bottom.constraint(equalTo: southButton.salg.top),
                westButton.right.constraint(equalTo: southButton.salg.left),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: stackView.salg.bottom),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                leftThumbstickView.top.constraint(equalTo: upButton.salg.top),
                leftThumbstickView.left.constraint(equalTo: leftButton.salg.left),
                leftThumbstickView.bottom.constraint(equalTo: downButton.salg.bottom),
                leftThumbstickView.right.constraint(equalTo: rightButton.salg.right),
                
                l1Button.bottom.constraint(equalTo: upButton.salg.top, constant: -20.0),
                l1Button.left.constraint(equalTo: view.salg.left, constant: 20.0),
                l1Button.width.constraint(equalTo: l1Button.salg.height, multiplier: 3.0 / 2.0),
                
                l2Button.left.constraint(equalTo: l1Button.salg.right, constant: 20.0),
                l2Button.centerY.constraint(equalTo: l1Button.salg.centerY),
                l2Button.width.constraint(equalTo: l2Button.salg.height, multiplier: 3.0 / 2.0),
                
                r1Button.bottom.constraint(equalTo: northButton.salg.top, constant: -20.0),
                r1Button.right.constraint(equalTo: view.salg.right, constant: -20.0),
                r1Button.width.constraint(equalTo: r1Button.salg.height, multiplier: 3.0 / 2.0),
                
                r2Button.right.constraint(equalTo: r1Button.salg.left, constant: -20.0),
                r2Button.centerY.constraint(equalTo: r1Button.salg.centerY),
                r2Button.width.constraint(equalTo: r2Button.salg.height, multiplier: 3.0 / 2.0),
                
                stackView.bottom.constraint(equalTo: view.salg.bottom, constant: -20.0),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                southButton.bottom.constraint(equalTo: startButton.salg.top),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                
                northButton.bottom.constraint(equalTo: eastButton.salg.top),
                northButton.right.constraint(equalTo: eastButton.salg.left),
                
                westButton.bottom.constraint(equalTo: southButton.salg.top),
                westButton.right.constraint(equalTo: southButton.salg.left),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: selectButton.salg.top),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                leftThumbstickView.top.constraint(equalTo: upButton.salg.top),
                leftThumbstickView.left.constraint(equalTo: leftButton.salg.left),
                leftThumbstickView.bottom.constraint(equalTo: downButton.salg.bottom),
                leftThumbstickView.right.constraint(equalTo: rightButton.salg.right),
                
                l1Button.left.constraint(equalTo: view.salg.left, constant: 20.0),
                l1Button.bottom.constraint(equalTo: upButton.salg.top, constant: -20.0),
                l1Button.width.constraint(equalTo: l1Button.salg.height, multiplier: 3.0 / 2.0),
                
                l2Button.left.constraint(equalTo: l1Button.salg.right, constant: 20.0),
                l2Button.centerY.constraint(equalTo: l1Button.salg.centerY),
                l2Button.width.constraint(equalTo: l2Button.salg.height, multiplier: 3.0 / 2.0),
                
                r1Button.right.constraint(equalTo: view.salg.right, constant: -20.0),
                r1Button.bottom.constraint(equalTo: upButton.salg.top, constant: -20.0),
                r1Button.width.constraint(equalTo: r1Button.salg.height, multiplier: 3.0 / 2.0),
                
                r2Button.right.constraint(equalTo: r1Button.salg.left, constant: -20.0),
                r2Button.centerY.constraint(equalTo: r1Button.salg.centerY),
                r2Button.width.constraint(equalTo: r2Button.salg.height, multiplier: 3.0 / 2.0),
                
                stackView.bottom.constraint(equalTo: view.salg.bottom, constant: -20.0),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
            
            guard let primaryRenderingView: UIView else {
                return
            }
            
            constraints.phone.landscape.append(contentsOf: [
                southButton.bottom.constraint(equalTo: stackView.salg.bottom),
                southButton.right.constraint(equalTo: eastButton.salg.left),
                
                eastButton.bottom.constraint(equalTo: southButton.salg.top),
                eastButton.right.constraint(equalTo: view.salg.right, constant: -20.0),
                
                northButton.bottom.constraint(equalTo: eastButton.salg.top),
                northButton.right.constraint(equalTo: eastButton.salg.left),
                
                westButton.bottom.constraint(equalTo: southButton.salg.top),
                westButton.right.constraint(equalTo: southButton.salg.left),
                
                upButton.left.constraint(equalTo: leftButton.salg.right),
                upButton.bottom.constraint(equalTo: leftButton.salg.top),
                
                leftButton.left.constraint(equalTo: view.salg.left, constant: 20.0),
                leftButton.bottom.constraint(equalTo: downButton.salg.top),
                
                downButton.left.constraint(equalTo: leftButton.salg.right),
                downButton.bottom.constraint(equalTo: stackView.salg.bottom),
                
                rightButton.left.constraint(equalTo: downButton.salg.right),
                rightButton.bottom.constraint(equalTo: downButton.salg.top),
                
                leftThumbstickView.top.constraint(equalTo: upButton.salg.top),
                leftThumbstickView.left.constraint(equalTo: leftButton.salg.left),
                leftThumbstickView.bottom.constraint(equalTo: downButton.salg.bottom),
                leftThumbstickView.right.constraint(equalTo: rightButton.salg.right),
                
                l1Button.top.constraint(equalTo: view.top, constant: 30.0),
                l1Button.left.constraint(equalTo: view.left, constant: 30.0),
                l1Button.width.constraint(equalTo: l1Button.salg.height, multiplier: 3.0 / 2.0),
                
                l2Button.left.constraint(equalTo: l1Button.salg.right, constant: 20.0),
                l2Button.centerY.constraint(equalTo: l1Button.salg.centerY),
                l2Button.width.constraint(equalTo: l2Button.salg.height, multiplier: 3.0 / 2.0),
                
                r1Button.top.constraint(equalTo: view.top, constant: 30.0),
                r1Button.right.constraint(equalTo: view.right, constant: -30.0),
                r1Button.width.constraint(equalTo: r1Button.salg.height, multiplier: 3.0 / 2.0),
                
                r2Button.right.constraint(equalTo: r1Button.salg.left, constant: -20.0),
                r2Button.centerY.constraint(equalTo: r1Button.salg.centerY),
                r2Button.width.constraint(equalTo: r2Button.salg.height, multiplier: 3.0 / 2.0),
                
                stackView.centerY.constraint(equalTo: primaryRenderingView.salg.bottom),
                stackView.centerX.constraint(equalTo: view.salg.centerX)
            ])
        }
    }
}
