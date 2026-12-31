//
//  ScreensController.swift
//  Folium
//
//  Created by Jarrod Norwell on 23/6/2026.
//

import ColourKit
import ConstraintKit
import MetalKit
import MultipeerConnectivity
import UIKit

import Cherry
import Mandarine
import Plum

class ScreensController : UIViewController {
    var constraints: (pad: (portrait: [NSLayoutConstraint], landscape: [NSLayoutConstraint]),
                      phone: (portrait: [NSLayoutConstraint], landscape: [NSLayoutConstraint])) = (([], []), ([], []))
    var commonConstraints: [NSLayoutConstraint] = []
    
    var primaryVisualEffectView: UIVisualEffectView? = nil
    var secondaryVisualEffectView: UIVisualEffectView? = nil
    
    var primaryRenderingView: UIView? = nil,
        primaryBackgroundRenderingView: UIView? = nil
    var secondaryRenderingView: UIView? = nil,
        secondaryBackgroundRenderingView: UIView? = nil
    
    var settingsButton: UIButton? = nil,
        selectButton: UIButton? = nil,
        startButton: UIButton? = nil
    
    var leftThumbstickView: ThumbstickView? = nil,
        rightThumbstickView: ThumbstickView? = nil
    
    var stackView: UIStackView? = nil
    
    var upButton: UIButton? = nil,
        downButton: UIButton? = nil,
        leftButton: UIButton? = nil,
        rightButton: UIButton? = nil
    
    var southButton: UIButton? = nil,
        eastButton: UIButton? = nil,
        northButton: UIButton? = nil,
        westButton: UIButton? = nil
    
    var l1Button: UIButton? = nil,
        r1Button: UIButton? = nil,
        l2Button: UIButton? = nil,
        r2Button: UIButton? = nil
    
    // Keypad
    var zeroButton: UIButton? = nil,
        oneButton: UIButton? = nil,
        twoButton: UIButton? = nil,
        threeButton: UIButton? = nil,
        fourButton: UIButton? = nil,
        fiveButton: UIButton? = nil,
        sixButton: UIButton? = nil,
        sevenButton: UIButton? = nil,
        eightButton: UIButton? = nil,
        nineButton: UIButton? = nil,
        asterixButton: UIButton? = nil,
        hashtagButton: UIButton? = nil
    
    var aButton: UIButton? = nil,
        bButton: UIButton? = nil,
        cButton: UIButton? = nil,
        xButton: UIButton? = nil,
        yButton: UIButton? = nil,
        zButton: UIButton? = nil
    
    var usedForMultiplayer: Bool = false
    var system: System = .cytrus
    
    // TODO: Modernization - Consider adopting prefersInterfaceOrientationLocked (iOS 26+)
    // as the modern replacement for orientation locking via supportedInterfaceOrientations.
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        traitCollection.userInterfaceIdiom == .pad ? .portrait : .allButUpsideDown
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        NotificationCenter.default.addObserver(forName: .applicationStateDidChange, object: nil, queue: .main) { notification in
            guard let applicationState: ApplicationState = notification.object as? ApplicationState else {
                return
            }
            
            Task {
                await self.applicationStateDidChange(applicationState)
            }
        }
        
        if let tabController: TabController = tabBarController as? TabController, let item = tabController.item {
            switch item {
            case .apricot(_):
                primaryRenderingView = MTKView()
                primaryBackgroundRenderingView = MTKView()
                
                if let primaryRenderingView = primaryRenderingView as? MTKView {
                    primaryRenderingView.contentScaleFactor = 1
                    primaryRenderingView.framebufferOnly = true
                    primaryRenderingView.preferredFramesPerSecond = 60
                }
                
                system = .apricot
            case .banana(_):
                primaryRenderingView = MTKView()
                primaryBackgroundRenderingView = MTKView()
                
                if let primaryRenderingView = primaryRenderingView as? MTKView {
                    primaryRenderingView.contentScaleFactor = 1
                    primaryRenderingView.framebufferOnly = true
                    primaryRenderingView.preferredFramesPerSecond = 60
                }
                
                system = .banana
            case .cherry(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .cherry
            case .cytrus(_):
                primaryRenderingView = MTKView()
                primaryBackgroundRenderingView = MTKView()
                
                secondaryRenderingView = MTKView()
                secondaryBackgroundRenderingView = MTKView()
                
                system = .cytrus
            case .durian(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .durian
            case .fig(_):
                primaryRenderingView = MTKView()
                primaryBackgroundRenderingView = MTKView()
                
                if let primaryRenderingView = primaryRenderingView as? MTKView {
                    primaryRenderingView.contentScaleFactor = 1
                    primaryRenderingView.framebufferOnly = true
                    primaryRenderingView.preferredFramesPerSecond = 60
                }
                
                system = .fig
            case .grape(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                secondaryRenderingView = UIImageView()
                secondaryBackgroundRenderingView = UIImageView()
                
                system = .grape
            case .guava(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .guava
            case .kiwi(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .kiwi
            case .lychee(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .lychee
            case .mandarine(_):
                primaryRenderingView = MTKView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .mandarine
            case .mango(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .mango
            case .plum(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .plum
            case .soursop(_):
                primaryRenderingView = MTKView()
                primaryBackgroundRenderingView = MTKView()
                
                if let primaryRenderingView = primaryRenderingView as? MTKView {
                    primaryRenderingView.contentScaleFactor = 1
                    primaryRenderingView.framebufferOnly = true
                    primaryRenderingView.preferredFramesPerSecond = 60
                }
                
                system = .soursop
            case .strawberry(_):
                primaryRenderingView = MTKView()
                primaryBackgroundRenderingView = MTKView()
                
                if let primaryRenderingView = primaryRenderingView as? MTKView {
                    primaryRenderingView.contentScaleFactor = 1
                    primaryRenderingView.framebufferOnly = true
                    primaryRenderingView.preferredFramesPerSecond = 60
                }
                
                system = .strawberry
            case .tomato(_):
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
                
                system = .tomato
            }
        } else {
            switch system {
            case .cherry:
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
            case .mandarine:
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
            case .plum:
                primaryRenderingView = UIImageView()
                primaryBackgroundRenderingView = UIImageView()
            default:
                break
            }
        }
        
        let effect: UIVisualEffect = if #available(iOS 26.0, *) {
            UIGlassEffect(style: .regular)
        } else {
            UIBlurEffect(style: .systemMaterial)
        }
        
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        primaryBackgroundRenderingView.translatesAutoresizingMaskIntoConstraints = false
        primaryBackgroundRenderingView.backgroundColor = .secondarySystemBackground
        switch type(of: primaryBackgroundRenderingView.self) {
        case is UIImageView.Type, is MTKView.Type:
            if #available(iOS 26.0, *) {
                primaryBackgroundRenderingView.clipsToBounds = true
                primaryBackgroundRenderingView.cornerConfiguration = UICornerConfiguration.corners(radius: UICornerRadius.fixed(32.0))
            } else {
                primaryBackgroundRenderingView.clipsToBounds = true
                primaryBackgroundRenderingView.layer.cornerCurve = .continuous
                primaryBackgroundRenderingView.layer.cornerRadius = 32.0
            }
        default:
            break
        }
        view.addSubview(primaryBackgroundRenderingView)
        
        primaryVisualEffectView = UIVisualEffectView(effect: effect)
        guard let primaryVisualEffectView: UIVisualEffectView else {
            return
        }
        primaryVisualEffectView.translatesAutoresizingMaskIntoConstraints = false
        if #available(iOS 26.0, *) {
            primaryVisualEffectView.clipsToBounds = true
            primaryVisualEffectView.cornerConfiguration = UICornerConfiguration.corners(radius: UICornerRadius.fixed(38.0))
        } else {
            primaryVisualEffectView.clipsToBounds = true
            primaryVisualEffectView.layer.cornerCurve = .continuous
            primaryVisualEffectView.layer.cornerRadius = 38.0
        }
        view.addSubview(primaryVisualEffectView)
        
        guard let primaryRenderingView: UIView else {
            return
        }
        primaryRenderingView.translatesAutoresizingMaskIntoConstraints = false
        primaryRenderingView.backgroundColor = .secondarySystemBackground
        switch type(of: primaryRenderingView.self) {
        case is UIImageView.Type, is MTKView.Type:
            if #available(iOS 26.0, *) {
                primaryRenderingView.clipsToBounds = true
                primaryRenderingView.cornerConfiguration = UICornerConfiguration.corners(radius: UICornerRadius.fixed(32.0))
            } else {
                primaryRenderingView.clipsToBounds = true
                primaryRenderingView.layer.cornerCurve = .continuous
                primaryRenderingView.layer.cornerRadius = 32.0
            }
        default:
            break
        }
        if type(of: primaryRenderingView) is UIImageView.Type {
            primaryVisualEffectView.contentView.addSubview(primaryRenderingView)
        } else {
            view.addSubview(primaryRenderingView)
        }
        
        // MARK: Secondary
        guard let secondaryBackgroundRenderingView: UIView else {
            return
        }
        secondaryBackgroundRenderingView.translatesAutoresizingMaskIntoConstraints = false
        secondaryBackgroundRenderingView.backgroundColor = .secondarySystemBackground
        switch type(of: secondaryBackgroundRenderingView.self) {
        case is UIImageView.Type, is MTKView.Type:
            if #available(iOS 26.0, *) {
                secondaryBackgroundRenderingView.clipsToBounds = true
                secondaryBackgroundRenderingView.cornerConfiguration = UICornerConfiguration.corners(radius: UICornerRadius.fixed(32.0))
            } else {
                secondaryBackgroundRenderingView.clipsToBounds = true
                secondaryBackgroundRenderingView.layer.cornerCurve = .continuous
                secondaryBackgroundRenderingView.layer.cornerRadius = 32.0
            }
        default:
            break
        }
        view.addSubview(secondaryBackgroundRenderingView)
        
        secondaryVisualEffectView = UIVisualEffectView(effect: effect)
        guard let secondaryVisualEffectView: UIVisualEffectView else {
            return
        }
        secondaryVisualEffectView.translatesAutoresizingMaskIntoConstraints = false
        if #available(iOS 26.0, *) {
            secondaryVisualEffectView.clipsToBounds = true
            secondaryVisualEffectView.cornerConfiguration = UICornerConfiguration.corners(radius: UICornerRadius.fixed(38.0))
        } else {
            secondaryVisualEffectView.clipsToBounds = true
            secondaryVisualEffectView.layer.cornerCurve = .continuous
            secondaryVisualEffectView.layer.cornerRadius = 38.0
        }
        view.addSubview(secondaryVisualEffectView)
        
        guard let secondaryRenderingView: UIView else {
            return
        }
        secondaryRenderingView.translatesAutoresizingMaskIntoConstraints = false
        secondaryRenderingView.backgroundColor = .secondarySystemBackground
        switch type(of: secondaryRenderingView.self) {
        case is UIImageView.Type, is MTKView.Type:
            if #available(iOS 26.0, *) {
                secondaryRenderingView.clipsToBounds = true
                secondaryRenderingView.cornerConfiguration = UICornerConfiguration.corners(radius: UICornerRadius.fixed(32.0))
            } else {
                secondaryRenderingView.clipsToBounds = true
                secondaryRenderingView.layer.cornerCurve = .continuous
                secondaryRenderingView.layer.cornerRadius = 32.0
            }
        default:
            break
        }
        secondaryRenderingView.isUserInteractionEnabled = true
        if type(of: secondaryRenderingView) is UIImageView.Type {
            secondaryVisualEffectView.contentView.addSubview(secondaryRenderingView)
        } else {
            view.addSubview(secondaryRenderingView)
        }
    }
    
    var item: LibraryItem? = nil
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tabBarItem.badgeValue = nil
        if let tabController: TabController = tabBarController as? TabController {
            item = tabController.item
        }
        
        guard let tabController: TabController = tabBarController as? TabController else {
            return
        }
        
        if #available(iOS 18.0, *) {
            tabController.setTabBarHidden(self.view.bounds.width > self.view.bounds.height, animated: true)
        }
    }
    
    override func viewWillTransition(to size: CGSize, with coordinator: any UIViewControllerTransitionCoordinator) {
        super.viewWillTransition(to: size, with: coordinator)
        guard let tabController: TabController = tabBarController as? TabController else {
            return
        }
        
        let isPad: Bool = traitCollection.userInterfaceIdiom == .pad
        coordinator.animate { context in } completion: { context in
            if #available(iOS 18.0, *) {
                tabController.setTabBarHidden(self.view.bounds.width > self.view.bounds.height, animated: true)
            }
            
            if self.view.bounds.height > self.view.bounds.width {
                self.view.removeConstraints(isPad ? self.constraints.pad.landscape : self.constraints.phone.landscape)
                self.view.addConstraints(isPad ? self.constraints.pad.portrait : self.constraints.phone.portrait)
            } else {
                self.view.removeConstraints(isPad ? self.constraints.pad.portrait : self.constraints.phone.portrait)
                self.view.addConstraints(isPad ? self.constraints.pad.landscape : self.constraints.phone.landscape)
            }
            
            self.view.setNeedsUpdateConstraints()
        }
    }
    
    func calculateAspectRatio(for system: System, isPortrait: Bool, secondary: Bool = false) -> CGFloat {
        let aspectRatio: (top: (portrait: CGFloat, landscape: CGFloat), bottom: (portrait: CGFloat, landscape: CGFloat)) = AspectRatioManager.aspectRatio(for: system)
        let topOrBottom: (portrait: CGFloat, landscape: CGFloat) = secondary ? aspectRatio.bottom : aspectRatio.top
        return isPortrait ? topOrBottom.portrait : topOrBottom.landscape
    }
    
    func applicationStateDidChange(_ applicationState: ApplicationState) async {}
    
    nonisolated func receive(frame: UIImage) {}
    nonisolated func receive(button: CherryButton, pressed: Bool) {}
    nonisolated func receive(button: MandarineButton, pressed: Bool) {}
    nonisolated func receive(button: PlumButton, pressed: Bool) {}
    
    nonisolated func send(button: CherryButton, pressed: Bool, system: System) {
        guard let tabController: TabController = tabBarController as? TabController else {
            return
        }
        
        let encoder: JSONEncoder = JSONEncoder()
        if #available(iOS 18.0, *) {
            guard let navigationController: UINavigationController = tabController.tabs[.gamesController].viewController as? UINavigationController,
                  let gamesController: GamesController = navigationController.viewControllers.first as? GamesController else {
                return
            }
            
            guard let session: MCSession = gamesController.session, session.connectedPeers.count > 0 else {
                return
            }
            
            do {
                let button: P2P.Cherry.Button = P2P.Cherry.Button(data: try encoder.encode(button), pressed: pressed)
                let packet: P2P.Packet = P2P.Packet(data: try encoder.encode(button), dataType: .button(system))
                try session.send(encoder.encode(packet), toPeers: session.connectedPeers, with: .reliable)
            } catch {
                print(error, error.localizedDescription)
            }
        }
    }
    
    nonisolated func send(button: MandarineButton, pressed: Bool, system: System) {
        guard let tabController: TabController = tabBarController as? TabController else {
            return
        }
        
        let encoder: JSONEncoder = JSONEncoder()
        if #available(iOS 18.0, *) {
            guard let navigationController: UINavigationController = tabController.tabs[.gamesController].viewController as? UINavigationController,
                  let gamesController: GamesController = navigationController.viewControllers.first as? GamesController else {
                return
            }
            
            guard let session: MCSession = gamesController.session, session.connectedPeers.count > 0 else {
                return
            }
            
            do {
                let button: P2P.Mandarine.Button = P2P.Mandarine.Button(data: try encoder.encode(button), pressed: pressed)
                let packet: P2P.Packet = P2P.Packet(data: try encoder.encode(button), dataType: .button(system))
                try session.send(encoder.encode(packet), toPeers: session.connectedPeers, with: .reliable)
            } catch {
                print(error, error.localizedDescription)
            }
        }
    }
    
    nonisolated func send(button: PlumButton, pressed: Bool, system: System) {
        guard let tabController: TabController = tabBarController as? TabController else {
            return
        }
        
        let encoder: JSONEncoder = JSONEncoder()
        if #available(iOS 18.0, *) {
            guard let navigationController: UINavigationController = tabController.tabs[.gamesController].viewController as? UINavigationController,
                  let gamesController: GamesController = navigationController.viewControllers.first as? GamesController else {
                return
            }
            
            guard let session: MCSession = gamesController.session, session.connectedPeers.count > 0 else {
                return
            }
            
            do {
                let button: P2P.Plum.Button = P2P.Plum.Button(data: try encoder.encode(button), pressed: pressed)
                let packet: P2P.Packet = P2P.Packet(data: try encoder.encode(button), dataType: .button(system))
                try session.send(encoder.encode(packet), toPeers: session.connectedPeers, with: .reliable)
            } catch {
                print(error, error.localizedDescription)
            }
        }
    }
    
    nonisolated func send(frame: UIImage, system: System) {
        guard let tabController: TabController = tabBarController as? TabController else {
            return
        }
        
        let encoder: JSONEncoder = JSONEncoder()
        if #available(iOS 18.0, *) {
            guard let navigationController: UINavigationController = tabController.tabs[.gamesController].viewController as? UINavigationController,
                  let gamesController: GamesController = navigationController.viewControllers.first as? GamesController else {
                return
            }
            
            guard let session: MCSession = gamesController.session, session.connectedPeers.count > 0 else {
                return
            }
            
            guard let data: Data = frame.pngData() else {
                return
            }
            
            do {
                let frame: P2P.Frame = P2P.Frame(data: data)
                let packet: P2P.Packet = P2P.Packet(data: try encoder.encode(frame), dataType: .frame(system))
                try session.send(encoder.encode(packet), toPeers: session.connectedPeers, with: .reliable)
            } catch {
                print(error, error.localizedDescription)
            }
        }
    }
    
    
    nonisolated func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        print(#function, #line, #file)
    }
    
    nonisolated func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        let decoder: JSONDecoder = JSONDecoder()
        do {
            let packet: P2P.Packet = try decoder.decode(P2P.Packet.self, from: data)
            switch packet.dataType {
            case .button(.cherry):
                let button: P2P.Cherry.Button = try decoder.decode(P2P.Cherry.Button.self, from: packet.data)
                self.receive(button: try decoder.decode(CherryButton.self, from: button.data), pressed: button.pressed)
            case .frame(.cherry):
                let frame: P2P.Frame = try decoder.decode(P2P.Frame.self, from: packet.data)
                guard let image: UIImage = UIImage(data: frame.data) else {
                    return
                }
                
                self.receive(frame: image)
            case .button(.mandarine):
                let button: P2P.Mandarine.Button = try decoder.decode(P2P.Mandarine.Button.self, from: packet.data)
                self.receive(button: try decoder.decode(MandarineButton.self, from: button.data), pressed: button.pressed)
            case .frame(.mandarine):
                let frame: P2P.Frame = try decoder.decode(P2P.Frame.self, from: packet.data)
                guard let image: UIImage = UIImage(data: frame.data) else {
                    return
                }
                
                self.receive(frame: image)
            case .button(.plum):
                let button: P2P.Plum.Button = try decoder.decode(P2P.Plum.Button.self, from: packet.data)
                self.receive(button: try decoder.decode(PlumButton.self, from: button.data), pressed: button.pressed)
            case .frame(.plum):
                let frame: P2P.Frame = try decoder.decode(P2P.Frame.self, from: packet.data)
                guard let image: UIImage = UIImage(data: frame.data) else {
                    return
                }
                
                self.receive(frame: image)
            default:
                break
            }
        } catch {
            print(error, error.localizedDescription)
        }
    }
}

extension ScreensController {
    func configureConstraintsForApricot() {
        guard let primaryBackgroundRenderingView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .apricot, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .apricot, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .apricot, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .apricot, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForBanana() {
        guard let primaryBackgroundRenderingView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .banana, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .banana, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .banana, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .banana, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForCherry() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .cherry, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .cherry, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .cherry, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .cherry, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForCytrus() {
        guard let primaryBackgroundRenderingView: UIView,
              let secondaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.centerY, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .cytrus, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
                
                secondaryBackgroundRenderingView.top.constraint(equalTo: view.salg.centerY, constant: 26.0),
                secondaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -46.0),
                secondaryBackgroundRenderingView.width.constraint(equalTo: secondaryBackgroundRenderingView.salg.height,
                                                                  multiplier: calculateAspectRatio(for: .cytrus, isPortrait: false, secondary: true)),
                secondaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX)
            ])
            
            constraints.pad.landscape.append(contentsOf: constraints.pad.portrait)
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .cytrus, isPortrait: true)),
                
                secondaryBackgroundRenderingView.top.constraint(equalTo: primaryBackgroundRenderingView.salg.bottom, constant: 26.0),
                secondaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                secondaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                secondaryBackgroundRenderingView.height.constraint(equalTo: secondaryBackgroundRenderingView.salg.width,
                                                                   multiplier: calculateAspectRatio(for: .cytrus, isPortrait: true, secondary: true)),
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.centerX, constant: -12.0),
                // primaryBackgroundRenderingView.height.constraint(equalTo: view.salg.height, multiplier: 2.0 / 3.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                multiplier: calculateAspectRatio(for: .cytrus, isPortrait: true)),
                
                secondaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                secondaryBackgroundRenderingView.left.constraint(equalTo: view.salg.centerX, constant: 12.0),
                secondaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                // secondaryBackgroundRenderingView.height.constraint(equalTo: view.salg.height, multiplier: 2.0 / 3.0),
                secondaryBackgroundRenderingView.height.constraint(equalTo: secondaryBackgroundRenderingView.salg.width,
                                                                  multiplier: calculateAspectRatio(for: .cytrus, isPortrait: true, secondary: true))
            ])
        }
    }
    
    func configureConstraintsForDurian() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .durian, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .durian, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .durian, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .durian, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForFig() {
        guard let primaryBackgroundRenderingView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .fig, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .fig, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .fig, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .fig, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForGrape() {
        guard let primaryBackgroundRenderingView: UIView,
              let secondaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.centerY, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .grape, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
                
                secondaryBackgroundRenderingView.top.constraint(equalTo: view.salg.centerY, constant: 26.0),
                secondaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -46.0),
                secondaryBackgroundRenderingView.width.constraint(equalTo: secondaryBackgroundRenderingView.salg.height,
                                                                  multiplier: calculateAspectRatio(for: .grape, isPortrait: false)),
                secondaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX)
            ])
            
            constraints.pad.landscape.append(contentsOf: constraints.pad.portrait)
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .grape, isPortrait: true)),
                
                secondaryBackgroundRenderingView.top.constraint(equalTo: primaryBackgroundRenderingView.salg.bottom, constant: 26.0),
                secondaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                secondaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                secondaryBackgroundRenderingView.height.constraint(equalTo: secondaryBackgroundRenderingView.salg.width,
                                                                   multiplier: calculateAspectRatio(for: .grape, isPortrait: true)),
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.centerX, constant: -12.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: view.salg.height, multiplier: 2.0 / 3.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .grape, isPortrait: false)),
                
                secondaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                secondaryBackgroundRenderingView.left.constraint(equalTo: view.salg.centerX, constant: 12.0),
                secondaryBackgroundRenderingView.height.constraint(equalTo: view.salg.height, multiplier: 2.0 / 3.0),
                secondaryBackgroundRenderingView.width.constraint(equalTo: secondaryBackgroundRenderingView.salg.height,
                                                                  multiplier: calculateAspectRatio(for: .grape, isPortrait: false))
            ])
        }
    }
    
    func configureConstraintsForGuava() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .guava, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .guava, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .guava, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .guava, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForKiwi() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .kiwi, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .kiwi, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .kiwi, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .kiwi, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForLychee() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .lychee, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .lychee, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .lychee, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .lychee, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForMandarine() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .mandarine, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .mandarine, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .mandarine, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .mandarine, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForMango() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .mango, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .mango, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .mango, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .mango, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForPlum() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .plum, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .plum, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .plum, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .plum, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForSoursop() {
        guard let primaryBackgroundRenderingView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .soursop, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .soursop, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .soursop, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .soursop, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForStrawberry() {
        guard let primaryBackgroundRenderingView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .strawberry, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .strawberry, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .strawberry, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .strawberry, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureConstraintsForTomato() {
        guard let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        if traitCollection.userInterfaceIdiom == .pad {
            constraints.pad.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 46.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 46.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -46.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .tomato, isPortrait: true))
            ])
            
            constraints.pad.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .tomato, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        } else {
            constraints.phone.portrait.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.left.constraint(equalTo: view.salg.left, constant: 26.0),
                primaryBackgroundRenderingView.right.constraint(equalTo: view.salg.right, constant: -26.0),
                primaryBackgroundRenderingView.height.constraint(equalTo: primaryBackgroundRenderingView.salg.width,
                                                                 multiplier: calculateAspectRatio(for: .tomato, isPortrait: true))
            ])
            
            constraints.phone.landscape.append(contentsOf: [
                primaryBackgroundRenderingView.top.constraint(equalTo: view.salg.top, constant: 26.0),
                primaryBackgroundRenderingView.bottom.constraint(equalTo: view.salg.bottom, constant: -26.0),
                primaryBackgroundRenderingView.width.constraint(equalTo: primaryBackgroundRenderingView.salg.height,
                                                                multiplier: calculateAspectRatio(for: .tomato, isPortrait: false)),
                primaryBackgroundRenderingView.centerX.constraint(equalTo: view.salg.centerX),
            ])
        }
    }
    
    func configureCommonConstraints() {
        guard let primaryVisualEffectView: UIVisualEffectView,
              let primaryRenderingView: UIView, let primaryBackgroundRenderingView: UIView else {
            return
        }
        
        commonConstraints.append(contentsOf: [
            primaryVisualEffectView.top.constraint(equalTo: primaryBackgroundRenderingView.salg.top, constant: -6.0),
            primaryVisualEffectView.left.constraint(equalTo: primaryBackgroundRenderingView.salg.left, constant: -6.0),
            primaryVisualEffectView.bottom.constraint(equalTo: primaryBackgroundRenderingView.salg.bottom, constant: 6.0),
            primaryVisualEffectView.right.constraint(equalTo: primaryBackgroundRenderingView.salg.right, constant: 6.0),
            
            primaryRenderingView.top.constraint(equalTo: primaryVisualEffectView.contentView.salg.top, constant: 6.0),
            primaryRenderingView.left.constraint(equalTo: primaryVisualEffectView.contentView.salg.left, constant: 6.0),
            primaryRenderingView.bottom.constraint(equalTo: primaryVisualEffectView.contentView.salg.bottom, constant: -6.0),
            primaryRenderingView.right.constraint(equalTo: primaryVisualEffectView.contentView.salg.right, constant: -6.0)
        ])
        
        guard let secondaryVisualEffectView: UIVisualEffectView,
              let secondaryRenderingView: UIView, let secondaryBackgroundRenderingView: UIView else {
            return
        }
        
        commonConstraints.append(contentsOf: [
            secondaryVisualEffectView.top.constraint(equalTo: secondaryBackgroundRenderingView.salg.top, constant: -6.0),
            secondaryVisualEffectView.left.constraint(equalTo: secondaryBackgroundRenderingView.salg.left, constant: -6.0),
            secondaryVisualEffectView.bottom.constraint(equalTo: secondaryBackgroundRenderingView.salg.bottom, constant: 6.0),
            secondaryVisualEffectView.right.constraint(equalTo: secondaryBackgroundRenderingView.salg.right, constant: 6.0),
            
            secondaryRenderingView.top.constraint(equalTo: secondaryVisualEffectView.contentView.salg.top, constant: 6.0),
            secondaryRenderingView.left.constraint(equalTo: secondaryVisualEffectView.contentView.salg.left, constant: 6.0),
            secondaryRenderingView.bottom.constraint(equalTo: secondaryVisualEffectView.contentView.salg.bottom, constant: -6.0),
            secondaryRenderingView.right.constraint(equalTo: secondaryVisualEffectView.contentView.salg.right, constant: -6.0)
        ])
    }
}
