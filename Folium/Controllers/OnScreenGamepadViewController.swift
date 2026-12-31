//
//  OnScreenGamepadViewController.swift
//
//  A transparent, multi-touch gamepad overlay with a built-in editor. It has
//  ready-made layouts for Sony, Nintendo, Xbox, SEGA, WonderSwan and
//  ColecoVision systems, and players can move, resize, add, remove, remap,
//  relabel and recolor every control. Their changes are saved automatically,
//  separately for each system and for portrait and landscape.
//
//  Add it to your game's view controller:
//
//      let gamepad = OnScreenGamepadViewController(style: .genesis6)
//      gamepad.delegate = self
//      gamepad.install(in: self)
//
//  Give the pad's menu button a menu, with a way into the layout editor:
//
//      gamepad.menu = UIMenu(children: [
//          UIAction(title: "Edit Controls") { [weak gamepad] _ in gamepad?.isCustomizing = true }
//      ])
//
//  Show the game behind the controls. It uses the shape of the system's own
//  screen unless you set another, and players can move and resize it:
//
//      gamepad.setGameView(metalView)
//      gamepad.gameAspectRatio = 10.0 / 9.0   // optional
//
//  Nintendo DS, 3DS and Wii U show a second screen by themselves, and every
//  other system shows one. On Wii U, the first is the TV and the second is
//  the GamePad. Give the second screen its view the same way:
//
//      gamepad.setGameView(secondMetalView, on: .second)
//
//  Use one profile per game or per emulator core to keep layouts apart:
//
//      OnScreenGamepadViewController(style: .snes, profile: "my-game")
//
//  Input: implement OnScreenGamepadDelegate, or poll `gamepad.state` once per
//  frame. Inputs are named by position, so they mean the same on every system.
//  Where a system's buttons have their own names, they map like this:
//
//      NES, Game Boy, GBA    A = faceRight, B = faceDown
//      Master System         1 = faceDown, 2 = faceRight
//      Genesis, Saturn       A = faceLeft, B = faceDown, C = faceRight,
//                            X = leftBumper, Y = faceUp, Z = rightBumper,
//                            Saturn L / R = leftTrigger / rightTrigger
//      Nintendo 64           A = faceDown, B = faceLeft, Z = leftTrigger,
//                            C buttons = second...
//      GameCube              A = faceDown, B = faceLeft, X = faceRight,
//                            Y = faceUp, L / R = triggers, Z = rightBumper
//      WonderSwan            X1 X2 X3 X4 = dpadUp, Right, Down, Left
//                            Y1 Y2 Y3 Y4 = secondUp, Right, Down, Left
//      ColecoVision          left fire = faceLeft, right fire = faceRight,
//                            keypad = key0...key9, keyStar, keyPound
//      Everywhere            Select, Back, Pause = minus or plus; Start = plus
//
//  To hide the home bar and stop edge swipes interrupting play, keep `gamepad`
//  in a property and add this to the parent:
//
//      override var childForScreenEdgesDeferringSystemGestures: UIViewController? { gamepad }
//      override var childForHomeIndicatorAutoHidden: UIViewController? { gamepad }
//
//  Every control and game screen stays inside the safe area by itself, clear of
//  the notch, home bar and any navigation or tab bar. So install(in:) fills the
//  whole view. If you add the view yourself, pin it to the edges of the view,
//  not the safe area. In SwiftUI, put .ignoresSafeArea() on the representable.
//

import UIKit

// MARK: - Inputs

enum GamepadButton: String, CaseIterable, Codable, Hashable, Sendable {
    case faceUp, faceDown, faceLeft, faceRight
    case dpadUp, dpadDown, dpadLeft, dpadRight
    /// A second set of directions: WonderSwan's Y pad, or Nintendo 64's C buttons.
    case secondUp, secondDown, secondLeft, secondRight
    case leftBumper, rightBumper
    case leftTrigger, rightTrigger
    case leftStickClick, rightStickClick
    case minus, plus
    case menu
    case key0, key1, key2, key3, key4, key5, key6, key7, key8, key9
    case keyStar, keyPound

    /// The name shown in the editor's menus.
    var name: String {
        switch self {
        case .faceUp: return "Top button"
        case .faceDown: return "Bottom button"
        case .faceLeft: return "Left button"
        case .faceRight: return "Right button"
        case .dpadUp: return "D-pad up"
        case .dpadDown: return "D-pad down"
        case .dpadLeft: return "D-pad left"
        case .dpadRight: return "D-pad right"
        case .secondUp: return "Second pad up"
        case .secondDown: return "Second pad down"
        case .secondLeft: return "Second pad left"
        case .secondRight: return "Second pad right"
        case .leftBumper: return "Left bumper"
        case .rightBumper: return "Right bumper"
        case .leftTrigger: return "Left trigger"
        case .rightTrigger: return "Right trigger"
        case .leftStickClick: return "Left stick press"
        case .rightStickClick: return "Right stick press"
        case .minus: return "Minus / Select"
        case .plus: return "Plus / Start"
        case .menu: return "Menu"
        case .keyStar: return "Key *"
        case .keyPound: return "Key #"
        default: return "Key " + rawValue.dropFirst(3)
        }
    }

    /// Short text for a new button, when the system has no name of its own.
    fileprivate var shortLabel: String {
        switch self {
        case .faceUp, .dpadUp, .secondUp: return "↑"
        case .faceDown, .dpadDown, .secondDown: return "↓"
        case .faceLeft, .dpadLeft, .secondLeft: return "←"
        case .faceRight, .dpadRight, .secondRight: return "→"
        case .leftBumper: return "L"
        case .rightBumper: return "R"
        case .leftTrigger: return "LT"
        case .rightTrigger: return "RT"
        case .leftStickClick: return "L3"
        case .rightStickClick: return "R3"
        case .minus: return "▭"
        case .plus: return "▷"
        case .menu: return "≡"
        case .keyStar: return "*"
        case .keyPound: return "#"
        default: return String(rawValue.dropFirst(3))
        }
    }

    /// Whether a thumb between two of these presses both. Keypad and system
    /// buttons only ever press the nearest one.
    fileprivate var canCombine: Bool {
        switch self {
        case .minus, .plus, .menu, .keyStar, .keyPound: return false
        default: return !rawValue.hasPrefix("key")
        }
    }

    fileprivate static let menuGroups: [(title: String, buttons: [GamepadButton])] = [
        ("Face buttons", [.faceUp, .faceDown, .faceLeft, .faceRight]),
        ("Shoulders", [.leftBumper, .rightBumper, .leftTrigger, .rightTrigger]),
        ("System", [.minus, .plus, .menu, .leftStickClick, .rightStickClick]),
        ("D-pad", [.dpadUp, .dpadDown, .dpadLeft, .dpadRight]),
        ("Second pad", [.secondUp, .secondDown, .secondLeft, .secondRight]),
        ("Keypad", [.key1, .key2, .key3, .key4, .key5, .key6, .key7, .key8, .key9,
                    .keyStar, .key0, .keyPound])
    ]
}

enum GamepadStick: String, Codable, Hashable, Sendable {
    case left, right
}

/// The shape that limits how far a stick can tilt.
enum GamepadStickBoundary: Sendable {
    /// Full diagonals report about 0.71 on each axis, like a physical stick.
    case circle
    /// Full diagonals report 1 on both axes.
    case square

    /// Distance from the center, where 1 is anywhere on the boundary.
    fileprivate func magnitude(_ vector: CGVector) -> CGFloat {
        switch self {
        case .circle: return hypot(vector.dx, vector.dy)
        case .square: return max(abs(vector.dx), abs(vector.dy))
        }
    }
}

enum GamepadPad: String, Codable, Hashable, Sendable {
    /// Sends dpadUp, dpadDown, dpadLeft and dpadRight.
    case main
    /// Sends secondUp, secondDown, secondLeft and secondRight.
    case second

    fileprivate var directions: (up: GamepadButton, down: GamepadButton, left: GamepadButton, right: GamepadButton) {
        switch self {
        case .main: return (.dpadUp, .dpadDown, .dpadLeft, .dpadRight)
        case .second: return (.secondUp, .secondDown, .secondLeft, .secondRight)
        }
    }
}

struct GamepadState: Equatable, Sendable {
    var pressed: Set<GamepadButton> = []
    /// Each axis is -1...1, or your stickMinValue...stickMaxValue. Right and
    /// up are the high end, as in GameController.
    var leftStick: CGVector = .zero
    var rightStick: CGVector = .zero

    func isPressed(_ button: GamepadButton) -> Bool { pressed.contains(button) }
}

enum GameDisplay: String, CaseIterable, Codable, Hashable, Sendable {
    case first, second
}

/// How two displays are placed. The first is on top, or on the left.
enum GameDisplayArrangement: String, CaseIterable, Codable, Sendable {
    /// Whichever of the other two makes the displays larger.
    case automatic
    case stacked
    case sideBySide
    /// The first as large as possible, with the second smaller next to it.
    case oneLarge

    fileprivate var name: String {
        switch self {
        case .automatic: return "Automatic"
        case .stacked: return "Stacked"
        case .sideBySide: return "Side by Side"
        case .oneLarge: return "One Large"
        }
    }
}

/// A player's choice of screen shape, instead of the game's own.
enum GameScreenShape: String, CaseIterable, Codable, Sendable {
    case standard, wide, stretched

    fileprivate var name: String {
        switch self {
        case .standard: return "4:3"
        case .wide: return "16:9"
        case .stretched: return "Stretch to Fill"
        }
    }

    /// Nil fills the space available.
    fileprivate var ratio: CGFloat? {
        switch self {
        case .standard: return 4.0 / 3.0
        case .wide: return 16.0 / 9.0
        case .stretched: return nil
        }
    }
}

/// How a player has moved and resized a screen from its automatic place. Kept
/// as fractions, so it carries over to screens of another size.
struct GameScreenPlacement: Codable, Equatable, Sendable {
    var scale: CGFloat = 1
    var dx: CGFloat = 0
    var dy: CGFloat = 0

    fileprivate func sanitized() -> GameScreenPlacement {
        func fix(_ value: CGFloat, _ range: ClosedRange<CGFloat>, _ fallback: CGFloat) -> CGFloat {
            value.isFinite ? min(max(value, range.lowerBound), range.upperBound) : fallback
        }
        return GameScreenPlacement(scale: fix(scale, 0.2...5, 1), dx: fix(dx, -1...1, 0), dy: fix(dy, -1...1, 0))
    }
}

// MARK: - Controls

enum GamepadColor: String, CaseIterable, Codable, Hashable, Sendable {
    case white, gray, red, orange, yellow, green, blue, purple, pink

    fileprivate var uiColor: UIColor {
        switch self {
        case .white: return UIColor(red: 1, green: 1, blue: 1, alpha: 1)
        case .gray: return UIColor(red: 0.62, green: 0.62, blue: 0.65, alpha: 1)
        case .red: return UIColor(red: 1, green: 0.36, blue: 0.34, alpha: 1)
        case .orange: return UIColor(red: 1, green: 0.62, blue: 0.2, alpha: 1)
        case .yellow: return UIColor(red: 1, green: 0.84, blue: 0.25, alpha: 1)
        case .green: return UIColor(red: 0.35, green: 0.85, blue: 0.45, alpha: 1)
        case .blue: return UIColor(red: 0.4, green: 0.66, blue: 1, alpha: 1)
        case .purple: return UIColor(red: 0.72, green: 0.55, blue: 1, alpha: 1)
        case .pink: return UIColor(red: 1, green: 0.55, blue: 0.8, alpha: 1)
        }
    }
}

/// One control in a layout. Sizes and distances are in design points, which
/// are scaled to suit the screen.
struct GamepadControl: Codable, Equatable, Identifiable, Sendable {

    enum Kind: Codable, Hashable, Sendable {
        case button(GamepadButton)
        case dpad(GamepadPad)
        case stick(GamepadStick)
    }

    enum Shape: String, Codable, Hashable, Sendable {
        /// For buttons: a circle or pill, a rounded rectangle, or no outline.
        case round, square, plain
        /// For d-pads.
        case cross, disc
    }

    enum Behavior: String, Codable, Hashable, Sendable {
        case normal
        /// Tap to hold down, tap again to let go.
        case toggle
        /// Presses about ten times a second while held.
        case turbo
    }

    enum HorizontalAnchor: String, Codable, Hashable, Sendable {
        case left, center, right
    }

    enum VerticalAnchor: String, Codable, Hashable, Sendable {
        case top
        /// For landscape. The top of the screen on a phone. Elsewhere, the top
        /// of the block of controls, where fingers can reach.
        case shoulder
        case bottom
    }

    var id: String
    var kind: Kind
    /// Text on the button. These draw as icons: △ ○ ✕ □ + − ≡ ▷ ◁ ▭
    var label = ""
    var shape: Shape = .round
    /// The player's choice of color. Nil uses the layout's own.
    var color: GamepadColor?
    /// The color on the original hardware, shown when that setting is on.
    var originalColor: GamepadColor?
    var behavior: Behavior = .normal

    var horizontal: HorizontalAnchor
    var vertical: VerticalAnchor
    /// From the anchored side edge, or from the middle, to the control's center.
    var x: CGFloat
    /// From the anchored top or bottom edge to the control's center.
    var y: CGFloat
    var width: CGFloat
    var height: CGFloat

    fileprivate static let sizeRange: ClosedRange<CGFloat> = 22...260
    fileprivate static let maxLabelLength = 10

    fileprivate var isMenuButton: Bool { kind == .button(.menu) }

    fileprivate mutating func resize(by factor: CGFloat) {
        let low = Self.sizeRange.lowerBound / min(width, height)
        let high = Self.sizeRange.upperBound / max(width, height)
        let limited = min(max(factor, min(low, 1)), max(high, 1))
        width *= limited
        height *= limited
    }

    /// Fixes values that a hand-edited or damaged layout file might hold.
    fileprivate func sanitized() -> GamepadControl {
        func fix(_ value: CGFloat, _ range: ClosedRange<CGFloat>, _ fallback: CGFloat) -> CGFloat {
            value.isFinite ? min(max(value, range.lowerBound), range.upperBound) : fallback
        }
        var copy = self
        copy.x = fix(x, -2000...2000, 0)
        copy.y = fix(y, -2000...2000, 100)
        copy.width = fix(width, Self.sizeRange, 60)
        copy.height = fix(height, Self.sizeRange, 60)
        copy.label = String(label.prefix(Self.maxLabelLength))
        switch kind {
        case .button: if shape == .cross || shape == .disc { copy.shape = .round }
        case .dpad: if shape != .disc { copy.shape = .cross }
        case .stick: copy.shape = .round
        }
        return copy
    }
}

// MARK: - Settings

/// Everything a player can change. Saved as JSON in UserDefaults.
struct GamepadSettings: Codable, Equatable, Sendable {
    var style: GamepadStyle
    /// 0.2...1
    var opacity: CGFloat = 1
    /// Size of the whole layout, 0.7...1.2
    var scale: CGFloat = 1
    var usesOriginalColors = false
    var isFilled = false
    var isHapticsEnabled = true
    /// Layouts the player has changed, by style and orientation.
    var layouts: [String: [GamepadControl]] = [:]

    // Optional, so settings saved before these existed still load.

    /// Screens the player has moved, by style and orientation, then display.
    private(set) var screens: [String: [String: GameScreenPlacement]]?
    /// Nil uses the game's own shape.
    var screenShape: GameScreenShape?
    /// Nil uses the arrangement your app chose.
    var screenArrangement: GameDisplayArrangement?

    init(style: GamepadStyle) {
        self.style = style
    }

    fileprivate static func key(_ style: GamepadStyle, isPortrait: Bool) -> String {
        style.rawValue + (isPortrait ? ".portrait" : ".landscape")
    }

    func controls(for style: GamepadStyle, isPortrait: Bool) -> [GamepadControl] {
        layouts[Self.key(style, isPortrait: isPortrait)] ?? style.controls(isPortrait: isPortrait)
    }

    /// Saves a layout, or forgets it if it's back to the original.
    mutating func setControls(_ controls: [GamepadControl], for style: GamepadStyle, isPortrait: Bool) {
        let isOriginal = controls == style.controls(isPortrait: isPortrait)
        layouts[Self.key(style, isPortrait: isPortrait)] = isOriginal ? nil : controls
    }

    fileprivate func placements(for style: GamepadStyle, isPortrait: Bool) -> [GameDisplay: GameScreenPlacement] {
        var result: [GameDisplay: GameScreenPlacement] = [:]
        for (name, placement) in screens?[Self.key(style, isPortrait: isPortrait)] ?? [:] {
            if let display = GameDisplay(rawValue: name) { result[display] = placement }
        }
        return result
    }

    fileprivate mutating func setPlacements(
        _ placements: [GameDisplay: GameScreenPlacement], for style: GamepadStyle, isPortrait: Bool
    ) {
        var saved: [String: GameScreenPlacement] = [:]
        for (display, placement) in placements where placement != GameScreenPlacement() {
            saved[display.rawValue] = placement
        }
        var all = screens ?? [:]
        all[Self.key(style, isPortrait: isPortrait)] = saved.isEmpty ? nil : saved
        screens = all.isEmpty ? nil : all
    }

    fileprivate func sanitized() -> GamepadSettings {
        var copy = self
        copy.opacity = opacity.isFinite ? min(max(opacity, 0.2), 1) : 1
        copy.scale = scale.isFinite ? min(max(scale, 0.7), 1.2) : 1
        copy.screens = screens?.mapValues { $0.mapValues { $0.sanitized() } }
        copy.layouts = Dictionary(uniqueKeysWithValues: layouts.map { key, controls in
            var seen: Set<String> = []
            var fixed = controls.prefix(80).map { $0.sanitized() }.filter { seen.insert($0.id).inserted }
            if key.hasSuffix(".portrait") {
                // Older versions placed portrait shoulder buttons from the top
                // of the block of controls, which was 454 points tall, or 370
                // if they were 24 points down. Keep them where they were.
                for index in fixed.indices where fixed[index].vertical == .shoulder {
                    fixed[index].vertical = .bottom
                    fixed[index].y = (abs(fixed[index].y - 24) < 0.5 ? 370 : 454) - fixed[index].y
                }
            }
            // Without a menu button, there may be no way back to the editor.
            if !fixed.contains(where: \.isMenuButton) {
                fixed.append(GamepadControl(
                    id: UUID().uuidString, kind: .button(.menu), label: "≡",
                    horizontal: .center, vertical: .top, x: 0, y: 40, width: 36, height: 36
                ))
            }
            return (key, fixed)
        })
        return copy
    }
}

// MARK: - Systems

enum GamepadStyle: String, CaseIterable, Codable, Hashable, Sendable {
    // Sony
    case playStation, psp, psVita
    // Nintendo
    case nintendo, nes, snes, gameBoyAdvance, nintendo64, gameCube, nintendoDS, nintendo3DS, wiiU
    // Microsoft
    case xbox
    // SEGA
    case masterSystem, genesis, genesis6, saturn, dreamcast
    // Others
    case wonderSwan, colecoVision

    var name: String {
        switch self {
        case .playStation: return "PlayStation"
        case .psp: return "PSP"
        case .psVita: return "PS Vita"
        case .nintendo: return "Switch"
        case .nes: return "NES / Game Boy"
        case .snes: return "SNES"
        case .gameBoyAdvance: return "Game Boy Advance"
        case .nintendo64: return "Nintendo 64"
        case .gameCube: return "GameCube"
        case .nintendoDS: return "Nintendo DS"
        case .nintendo3DS: return "Nintendo 3DS"
        case .wiiU: return "Wii U"
        case .xbox: return "Xbox"
        case .masterSystem: return "Master System / Game Gear"
        case .genesis: return "Genesis / Mega Drive, 3 buttons"
        case .genesis6: return "Genesis / Mega Drive, 6 buttons"
        case .saturn: return "Saturn"
        case .dreamcast: return "Dreamcast"
        case .wonderSwan: return "WonderSwan"
        case .colecoVision: return "ColecoVision"
        }
    }

    fileprivate static let menuGroups: [(title: String, styles: [GamepadStyle])] = [
        ("Sony", [.playStation, .psp, .psVita]),
        ("Nintendo", [.nintendo, .nes, .snes, .gameBoyAdvance, .nintendo64, .gameCube, .nintendoDS, .nintendo3DS, .wiiU]),
        ("Xbox", [.xbox]),
        ("SEGA", [.masterSystem, .genesis, .genesis6, .saturn, .dreamcast]),
        ("Others", [.wonderSwan, .colecoVision])
    ]

    /// Whether this system has two screens.
    var hasSecondScreen: Bool { self == .nintendoDS || self == .nintendo3DS || self == .wiiU }

    /// The shape of the second screen: a touchscreen on each of these.
    var secondAspectRatio: CGFloat { self == .wiiU ? 854.0 / 480.0 : 4.0 / 3.0 }

    /// The shape of this system's screen, or how its games looked on a TV.
    func aspectRatio(isPortrait: Bool) -> CGFloat {
        switch self {
        case .psp: return 480.0 / 272.0
        case .psVita: return 960.0 / 544.0
        case .nintendo, .wiiU, .xbox: return 16.0 / 9.0
        case .gameBoyAdvance: return 3.0 / 2.0
        // The upper screen. The lower one is 4:3.
        case .nintendo3DS: return 400.0 / 240.0
        // The WonderSwan is turned on its side in portrait.
        case .wonderSwan: return isPortrait ? 144.0 / 224.0 : 224.0 / 144.0
        default: return 4.0 / 3.0
        }
    }

    /// The original layout for this system, before any player changes.
    func controls(isPortrait: Bool) -> [GamepadControl] {
        var pad = LayoutBuilder(isPortrait: isPortrait)

        switch self {
        case .playStation, .psp, .psVita:
            pad.dpad(at: .main)
            pad.stick(.left, on: .left, at: .lower)
            if self != .psp { pad.stick(.right, on: .right, at: .lower) }
            pad.diamond(up: ("△", .green), right: ("○", .red), down: ("✕", .blue), left: ("□", .pink))
            if self == .playStation {
                pad.shoulders(left: [(.leftTrigger, "L2"), (.leftBumper, "L1")],
                              right: [(.rightTrigger, "R2"), (.rightBumper, "R1")])
            } else {
                pad.shoulders(left: [(.leftBumper, "L")], right: [(.rightBumper, "R")])
            }
            pad.system(select: "▭", start: "▷")

        case .nintendo, .wiiU:
            pad.stick(.left, on: .left, at: .main)
            pad.dpad(at: .lower)
            pad.stick(.right, on: .right, at: .lower)
            pad.diamond(up: ("X", nil), right: ("A", nil), down: ("B", nil), left: ("Y", nil))
            pad.shoulders(left: [(.leftTrigger, "ZL"), (.leftBumper, "L")],
                          right: [(.rightTrigger, "ZR"), (.rightBumper, "R")])
            pad.system(select: "−", start: "+")

        case .xbox:
            pad.stick(.left, on: .left, at: .main)
            pad.dpad(at: .lower)
            pad.stick(.right, on: .right, at: .lower)
            pad.diamond(up: ("Y", .yellow), right: ("B", .red), down: ("A", .green), left: ("X", .blue))
            pad.shoulders(left: [(.leftTrigger, "LT"), (.leftBumper, "LB")],
                          right: [(.rightTrigger, "RT"), (.rightBumper, "RB")])
            pad.system(select: "◁", start: "▷")

        case .nes:
            pad.dpad(at: .single)
            pad.twoButtons(outer: (.faceRight, "A"), inner: (.faceDown, "B"), color: .red)
            pad.system(select: "▭", start: "▷", beside: .single)

        case .gameBoyAdvance:
            pad.dpad(at: .single)
            pad.twoButtons(outer: (.faceRight, "A"), inner: (.faceDown, "B"), color: .purple)
            pad.shoulders(left: [(.leftBumper, "L")], right: [(.rightBumper, "R")], over: .single)
            pad.system(select: "▭", start: "▷", beside: .single)

        case .snes:
            pad.dpad(at: .single)
            pad.diamond(at: .single, up: ("X", .blue), right: ("A", .red), down: ("B", .yellow), left: ("Y", .green))
            pad.shoulders(left: [(.leftBumper, "L")], right: [(.rightBumper, "R")], over: .single)
            pad.system(select: "▭", start: "▷", beside: .single)

        case .nintendoDS:
            pad.dpad(at: .single)
            pad.diamond(at: .single, up: ("X", nil), right: ("A", nil), down: ("B", nil), left: ("Y", nil))
            pad.shoulders(left: [(.leftBumper, "L")], right: [(.rightBumper, "R")], over: .single)
            pad.system(select: "▭", start: "▷", beside: .single)

        case .nintendo3DS:
            pad.stick(.left, on: .left, at: .main)
            pad.dpad(at: .lower)
            pad.diamond(up: ("X", .blue), right: ("A", .red), down: ("B", .yellow), left: ("Y", .green))
            pad.shoulders(left: [(.leftBumper, "L")], right: [(.rightBumper, "R")])
            pad.system(select: "▭", start: "▷")

        case .nintendo64:
            pad.stick(.left, on: .left, at: .main)
            pad.dpad(at: .lower)
            pad.twoButtons(at: .main, outer: (.faceDown, "A"), inner: (.faceLeft, "B"),
                           color: .blue, innerColor: .green, isOuterLower: true)
            // The C buttons go where other systems have a camera stick.
            pad.cluster(on: .right, at: .lower, [
                (.secondUp, "↑"), (.secondRight, "→"), (.secondDown, "↓"), (.secondLeft, "←")
            ], color: .yellow)
            pad.shoulders(left: [(.leftTrigger, "Z"), (.leftBumper, "L")], right: [(.rightBumper, "R")])
            pad.system(select: nil, start: "▷")

        case .gameCube:
            pad.stick(.left, on: .left, at: .main)
            pad.dpad(at: .lower)
            pad.gameCubeButtons()
            pad.stick(.right, on: .right, at: .lower, color: .yellow)
            pad.shoulders(left: [(.leftTrigger, "L")], right: [(.rightTrigger, "R"), (.rightBumper, "Z")])
            pad.system(select: nil, start: "▷")

        case .masterSystem:
            pad.dpad(at: .single)
            pad.twoButtons(outer: (.faceRight, "2"), inner: (.faceDown, "1"), color: nil)
            pad.system(select: nil, start: "▷", beside: .single)

        case .genesis:
            pad.dpad(at: .single)
            pad.genesisButtons(hasUpperRow: false)
            pad.system(select: "▭", start: "▷", beside: .single)

        case .genesis6:
            pad.dpad(at: .single)
            pad.genesisButtons(hasUpperRow: true)
            pad.system(select: "▭", start: "▷", beside: .single)

        case .saturn:
            pad.dpad(at: .single)
            pad.genesisButtons(hasUpperRow: true)
            pad.shoulders(left: [(.leftTrigger, "L")], right: [(.rightTrigger, "R")], over: .single)
            pad.system(select: nil, start: "▷", beside: .single)

        case .dreamcast:
            pad.stick(.left, on: .left, at: .main)
            pad.dpad(at: .lower)
            pad.diamond(up: ("Y", .green), right: ("B", .blue), down: ("A", .red), left: ("X", .yellow))
            pad.shoulders(left: [(.leftTrigger, "L")], right: [(.rightTrigger, "R")])
            pad.system(select: nil, start: "▷")

        case .wonderSwan:
            pad.wonderSwan()

        case .colecoVision:
            pad.colecoVision()
        }
        return pad.controls
    }

    /// What this system calls an input, for buttons added in the editor.
    fileprivate func label(for button: GamepadButton) -> String {
        controls(isPortrait: false).first { $0.kind == .button(button) }?.label ?? button.shortLabel
    }
}

/// Builds the original layouts from one shared set of places and sizes, so a
/// thumb finds the same thing in the same spot on every system.
///
/// Positions are measured from the side edge, and down from the top of the
/// block of controls. The two sides mirror each other.
private struct LayoutBuilder {

    static let landscapeHeight: CGFloat = 345
    static let portraitHeight: CGFloat = 370

    /// Where a thumb rests.
    enum Place {
        /// The main spot on each side.
        case main
        /// The second spot: further in for landscape, underneath for portrait.
        case lower
        /// The main spot when there's no second one. Lower down in portrait.
        case single
    }

    typealias Item = (button: GamepadButton, label: String)
    typealias Face = (label: String, color: GamepadColor?)

    let isPortrait: Bool
    private(set) var controls: [GamepadControl] = []

    init(isPortrait: Bool) {
        self.isPortrait = isPortrait
    }

    // MARK: Shared measurements

    private var blockHeight: CGFloat { isPortrait ? Self.portraitHeight : Self.landscapeHeight }
    private var stickSize: CGFloat { isPortrait ? 130 : 122 }
    private var dpadSize: CGFloat { isPortrait ? 138 : 130 }
    private var buttonSize: CGFloat { isPortrait ? 56 : 50 }
    /// Slimmer than the buttons in portrait, to leave the game more room.
    private var shoulderHeight: CGFloat { isPortrait ? 48 : 50 }
    /// From the middle of a group of four to each button.
    private var spread: CGFloat { isPortrait ? 50 : 46 }
    /// Used where a system has only two action buttons.
    private var largeSize: CGFloat { isPortrait ? 70 : 64 }
    private var systemSize: CGFloat { isPortrait ? 34 : 36 }

    private func spot(_ place: Place) -> (x: CGFloat, y: CGFloat) {
        switch place {
        case .main: return isPortrait ? (110, 142) : (100, 194)
        case .lower: return isPortrait ? (110, 300) : (228, 275)
        case .single: return isPortrait ? (110, 286) : (100, 194)
        }
    }

    // MARK: Pieces

    private mutating func add(
        _ id: String, _ kind: GamepadControl.Kind, _ label: String, _ shape: GamepadControl.Shape,
        _ side: GamepadControl.HorizontalAnchor, _ x: CGFloat, _ y: CGFloat,
        _ width: CGFloat, _ height: CGFloat,
        from vertical: GamepadControl.VerticalAnchor = .bottom, color: GamepadColor? = nil
    ) {
        controls.append(GamepadControl(
            id: id, kind: kind, label: label, shape: shape, originalColor: color,
            horizontal: side, vertical: vertical,
            x: x, y: vertical == .bottom ? blockHeight - y : y, width: width, height: height
        ))
    }

    private mutating func button(
        _ item: Item, _ side: GamepadControl.HorizontalAnchor,
        _ x: CGFloat, _ y: CGFloat, size: CGFloat, color: GamepadColor? = nil
    ) {
        add(item.button.rawValue, .button(item.button), item.label, .round, side, x, y, size, size, color: color)
    }

    mutating func dpad(at place: Place, shape: GamepadControl.Shape = .cross) {
        let (x, y) = spot(place)
        add("dpad", .dpad(.main), "", shape, .left, x, y, dpadSize, dpadSize)
    }

    mutating func stick(
        _ stick: GamepadStick, on side: GamepadControl.HorizontalAnchor, at place: Place, color: GamepadColor? = nil
    ) {
        let (x, y) = spot(place)
        add("stick." + stick.rawValue, .stick(stick), "", .round, side, x, y, stickSize, stickSize, color: color)
    }

    mutating func diamond(at place: Place = .main, up: Face, right: Face, down: Face, left: Face) {
        let (x, y) = spot(place)
        button((.faceUp, up.label), .right, x, y - spread, size: buttonSize, color: up.color)
        button((.faceRight, right.label), .right, x - spread, y, size: buttonSize, color: right.color)
        button((.faceDown, down.label), .right, x, y + spread, size: buttonSize, color: down.color)
        button((.faceLeft, left.label), .right, x + spread, y, size: buttonSize, color: left.color)
    }

    /// Four smaller buttons in the order top, right, bottom, left. They take
    /// up about as much room as a stick.
    mutating func cluster(
        on side: GamepadControl.HorizontalAnchor, at place: Place, dy: CGFloat = 0,
        _ items: [Item], color: GamepadColor? = nil
    ) {
        let (x, y) = spot(place)
        let size: CGFloat = isPortrait ? 50 : 44
        let spread: CGFloat = isPortrait ? 46 : 42
        let outward: CGFloat = side == .right ? -1 : 1
        let offsets: [(dx: CGFloat, dy: CGFloat)] = [(0, -1), (1, 0), (0, 1), (-1, 0)]
        for (item, offset) in zip(items, offsets) {
            button(item, side, x + outward * offset.dx * spread, y + dy + offset.dy * spread, size: size, color: color)
        }
    }

    mutating func twoButtons(
        at place: Place = .single, outer: Item, inner: Item,
        color: GamepadColor?, innerColor: GamepadColor? = nil, isOuterLower: Bool = false
    ) {
        let (x, y) = spot(place)
        let dx: CGFloat = isPortrait ? 38 : 35
        let dy: CGFloat = (isPortrait ? 21 : 19) * (isOuterLower ? -1 : 1)
        button(inner, .right, x + dx, y + dy, size: largeSize, color: innerColor ?? color)
        button(outer, .right, x - dx, y - dy, size: largeSize, color: color)
    }

    /// Genesis and Saturn: A, B and C in a rising row, with X, Y and Z above.
    mutating func genesisButtons(hasUpperRow: Bool) {
        let low: [Item] = [(.faceLeft, "A"), (.faceDown, "B"), (.faceRight, "C")]
        let high: [Item] = [(.leftBumper, "X"), (.faceUp, "Y"), (.rightBumper, "Z")]
        let (_, y) = spot(.single)
        let x: CGFloat = isPortrait ? 110 : 112
        let dx: CGFloat = isPortrait ? 52 : 60
        let dy: CGFloat = isPortrait ? 29 : 32
        let half: CGFloat = isPortrait ? 30 : 31
        let size: CGFloat = isPortrait ? 50 : (hasUpperRow ? 50 : 56)
        for index in 0..<3 {
            let step = CGFloat(1 - index)
            let rowY = y + dy * step
            button(low[index], .right, x + dx * step, rowY + (hasUpperRow ? half : 0), size: size)
            if hasUpperRow { button(high[index], .right, x + dx * step, rowY - half, size: size) }
        }
    }

    /// A large A with B, X and Y around it.
    mutating func gameCubeButtons() {
        let small: CGFloat = isPortrait ? 46 : 44
        let (x, y): (CGFloat, CGFloat) = isPortrait ? (110, 148) : (112, 194)
        button((.faceDown, "A"), .right, x, y, size: 66, color: .green)
        button((.faceLeft, "B"), .right, x + 65, y + (isPortrait ? 18 : 6), size: small, color: .red)
        button((.faceRight, "X"), .right, x - 65, y - 8, size: small)
        button((.faceUp, "Y"), .right, x + 6, y - 65, size: small)
    }

    /// One or two shoulder buttons a side, outermost first. Either way they
    /// take up the same width. `over` is the place they sit above in portrait.
    mutating func shoulders(left: [Item], right: [Item], over place: Place = .main) {
        let full: CGFloat = isPortrait ? 156 : 160
        let gap: CGFloat = 8
        let center = isPortrait ? spot(.main).x : 109
        let sides: [(GamepadControl.HorizontalAnchor, [Item])] = [(.left, left), (.right, right)]
        for (side, items) in sides {
            let count = CGFloat(items.count)
            let width = (full - gap * (count - 1)) / count
            for (index, item) in items.enumerated() {
                let x = center - full / 2 + width / 2 + (width + gap) * CGFloat(index)
                let id = item.button.rawValue
                if isPortrait {
                    // Placed from the bottom, like everything below them, so
                    // the distance between the two never changes.
                    add(id, .button(item.button), item.label, .round, side, x,
                        place == .single ? 164 : 24, width, shoulderHeight)
                } else {
                    add(id, .button(item.button), item.label, .round, side, x, 40, width, shoulderHeight,
                        from: .shoulder)
                }
            }
        }
    }

    /// Select, Start and Menu: small round buttons, the same on every system.
    /// In portrait they stack in the gap between the two sides, level with
    /// `place`, so they take no height away from the game.
    mutating func system(select: String?, start: String?, beside place: Place = .lower) {
        var items: [Item] = []
        if isPortrait { items.append((.menu, "≡")) }
        if let select { items.append((.minus, select)) }
        if let start { items.append((.plus, start)) }

        if isPortrait {
            for (index, item) in items.enumerated() {
                let step = CGFloat(index) - CGFloat(items.count - 1) / 2
                button(item, .center, 0, spot(place).y + step * 50, size: systemSize)
            }
        } else {
            // Menu is level with the shoulder buttons. The others are in a
            // row along the bottom.
            add("menu", .button(.menu), "≡", .round, .center, 0, 40, systemSize, systemSize, from: .top)
            for (index, item) in items.enumerated() {
                let step = CGFloat(index) - CGFloat(items.count - 1) / 2
                button(item, .center, step * 52, blockHeight - systemSize / 2, size: systemSize)
            }
        }
    }

    /// Two four-button pads. In landscape, the Y pad is above the X pad with
    /// A and B on the right. In portrait the console is turned on its side, so
    /// the pads sit side by side, each turned a quarter, with A and B above.
    mutating func wonderSwan() {
        let main: [Item] = [(.dpadUp, "X1"), (.dpadRight, "X2"), (.dpadDown, "X3"), (.dpadLeft, "X4")]
        let second: [Item] = [(.secondUp, "Y1"), (.secondRight, "Y2"), (.secondDown, "Y3"), (.secondLeft, "Y4")]
        if isPortrait {
            func turned(_ items: [Item]) -> [Item] { Array(items[1...]) + [items[0]] }
            cluster(on: .left, at: .single, dy: 6, turned(second))
            cluster(on: .right, at: .single, dy: 6, turned(main))
            button((.faceDown, "B"), .right, 146, 180, size: buttonSize)
            button((.faceRight, "A"), .right, 74, 180, size: buttonSize)
        } else {
            cluster(on: .left, at: .main, dy: -84, second)
            cluster(on: .left, at: .main, dy: 66, main)
            twoButtons(outer: (.faceRight, "A"), inner: (.faceDown, "B"), color: nil)
        }
        system(select: nil, start: "▷", beside: .single)
    }

    /// A joystick, two fire buttons and the twelve-key keypad.
    mutating func colecoVision() {
        dpad(at: .single, shape: .disc)
        twoButtons(outer: (.faceRight, "R"), inner: (.faceLeft, "L"), color: .red)

        let keys: [Item] = [
            (.key1, "1"), (.key2, "2"), (.key3, "3"), (.key4, "4"), (.key5, "5"), (.key6, "6"),
            (.key7, "7"), (.key8, "8"), (.key9, "9"), (.keyStar, "*"), (.key0, "0"), (.keyPound, "#")
        ]
        for (index, key) in keys.enumerated() {
            let column = CGFloat(index % 3 - 1), row = CGFloat(index / 3)
            let id = key.button.rawValue
            if isPortrait {
                add(id, .button(key.button), key.label, .square, .center, 74 * column, 21 + 50 * row, 66, 42)
            } else {
                // Above the fire buttons, in line with them.
                add(id, .button(key.button), key.label, .square, .right,
                    spot(.main).x - 52 * column, -2 + 40 * row, 46, 34)
            }
        }
        system(select: nil, start: nil, beside: .single)
    }
}

// MARK: - Delegate

@MainActor
protocol OnScreenGamepadDelegate: AnyObject {
    func gamepad(_ gamepad: OnScreenGamepadViewController, didPress button: GamepadButton)
    func gamepad(_ gamepad: OnScreenGamepadViewController, didRelease button: GamepadButton)
    func gamepad(_ gamepad: OnScreenGamepadViewController, didMove stick: GamepadStick, to value: CGVector)
    /// The editor opened or closed. Pause the game while it's open.
    func gamepad(_ gamepad: OnScreenGamepadViewController, didChangeCustomizing isCustomizing: Bool)
}

// Every method is optional.
extension OnScreenGamepadDelegate {
    func gamepad(_ gamepad: OnScreenGamepadViewController, didPress button: GamepadButton) {}
    func gamepad(_ gamepad: OnScreenGamepadViewController, didRelease button: GamepadButton) {}
    func gamepad(_ gamepad: OnScreenGamepadViewController, didMove stick: GamepadStick, to value: CGVector) {}
    func gamepad(_ gamepad: OnScreenGamepadViewController, didChangeCustomizing isCustomizing: Bool) {}
}

// MARK: - View controller

final class OnScreenGamepadViewController: UIViewController {

    weak var delegate: OnScreenGamepadDelegate?

    /// The current input, for games that poll once per frame. Sticks are in
    /// the range set by stickMinValue and stickMaxValue.
    var state: GamepadState {
        var state = pad.state
        state.leftStick = scaled(state.leftStick)
        state.rightStick = scaled(state.rightStick)
        return state
    }

    /// The current input with sticks always -1...1, whatever range you set.
    var normalizedState: GamepadState { pad.state }

    /// One stick's position as Floats, between stickMinValue and stickMaxValue.
    func stickValue(_ stick: GamepadStick) -> (x: Float, y: Float) {
        let value = stick == .left ? state.leftStick : state.rightStick
        return (Float(value.dx), Float(value.dy))
    }

    /// The system whose layout is showing. Players can change it in the editor.
    var style: GamepadStyle {
        get { pad.settings.style }
        set { pad.changeSettings { $0.style = newValue } }
    }

    /// Opens or closes the editor. No input is sent while it's open.
    var isCustomizing: Bool {
        get { pad.isEditing }
        set {
            guard newValue != pad.isEditing else { return }
            pad.isEditing = newValue
            delegate?.gamepad(self, didChangeCustomizing: newValue)
        }
    }

    /// Opens from the pad's menu button. While this is set, that button doesn't
    /// send `.menu` to the delegate. To change what's in it, set it again.
    var menu: UIMenu? {
        get { pad.menu }
        set { pad.menu = newValue }
    }

    /// Everything the player can change. Setting it saves it.
    var settings: GamepadSettings {
        get { pad.settings }
        set { pad.changeSettings { $0 = newValue.sanitized() } }
    }

    // MARK: Game display

    /// Holds the game's display, behind the controls. It is laid out for you:
    /// centered in landscape, and at the top of the screen in portrait.
    /// Clear by default. Touches that miss the controls reach its subviews.
    var gameContainerView: UIView { pad.gameContainer }

    /// Width divided by height, such as 16.0 / 9.0. The container is as large
    /// as fits at this shape. Nil fills the space available. Until you set
    /// this, it follows the system: 4:3 for PlayStation, 3:2 for Game Boy
    /// Advance, and so on. Players can pick another shape in the editor.
    var gameAspectRatio: CGFloat? {
        get { pad.gameAspectRatio }
        set { pad.gameAspectRatio = newValue }
    }

    /// The least space, in points, between the game and every edge of the
    /// device's screen. The safe area counts toward it, and the game never
    /// leaves the safe area. It holds when players move or enlarge it too.
    var screenPadding: CGFloat {
        get { pad.screenPadding }
        set { pad.screenPadding = max(newValue, 0) }
    }

    /// Space between two displays, in points. They shrink to make room for it.
    var displayGap: CGFloat {
        get { pad.displayGap }
        set { pad.displayGap = max(newValue, 0) }
    }

    /// Goes back to the system's own shapes after setting either ratio.
    func useSystemAspectRatio() {
        pad.usesSystemAspectRatio = true
        pad.usesSystemSecondRatio = true
    }

    /// Allows a second display. It only ever shows on systems that have two
    /// screens, so this is for turning it off there. On by default.
    var isSecondDisplayEnabled: Bool {
        get { pad.isSecondDisplayEnabled }
        set { pad.isSecondDisplayEnabled = newValue }
    }

    /// Whether the second display is showing now.
    var isSecondDisplayVisible: Bool { pad.showsSecondDisplay }

    /// Holds the second display. Hidden on systems with one screen.
    var secondGameContainerView: UIView { pad.secondGameContainer }

    /// The second display's width divided by its height. Unless one is large,
    /// both displays are the same height, so other shapes get other widths.
    /// Like gameAspectRatio, it follows the system until you set it.
    var secondGameAspectRatio: CGFloat? {
        get { pad.secondGameAspectRatio }
        set { pad.secondGameAspectRatio = newValue }
    }

    /// How two displays are placed, unless the player has chosen for themselves.
    var displayArrangement: GameDisplayArrangement {
        get { pad.displayArrangement }
        set { pad.displayArrangement = newValue }
    }

    /// Text at the top of the screen, such as "60 FPS 100%". Nil hides it.
    var statusText: String? {
        get { pad.statusLabel.text }
        set { pad.statusLabel.text = newValue }
    }

    // MARK: Tuning

    /// Points to move the left and right controls out toward the edges of the
    /// safe area, where they stop. Negative values move them inward.
    var marginOffset: CGFloat {
        get { pad.marginOffset }
        set { pad.marginOffset = newValue }
    }

    /// Points to move the controls down, as far as the safe area, or up if
    /// negative. In landscape, the shoulder buttons move the other way, so
    /// both groups move toward their nearest edge, or inward if negative.
    var yMarginOffset: CGFloat {
        get { pad.yMarginOffset }
        set { pad.yMarginOffset = newValue }
    }

    /// Value reported when a stick is fully left or fully down.
    var stickMinValue: Float = -1
    /// Value reported when a stick is fully right or fully up. A stick at rest
    /// reports the midpoint of the two.
    var stickMaxValue: Float = 1

    /// The shape that limits how far the sticks can tilt.
    var stickBoundary: GamepadStickBoundary {
        get { pad.stickBoundary }
        set { pad.stickBoundary = newValue }
    }

    /// Fraction of a stick's radius the finger must travel to reach full tilt.
    /// Lower values need less movement.
    var stickTravel: Float {
        get { Float(pad.stickTravel) }
        set { pad.stickTravel = max(CGFloat(newValue), 0.05) }
    }

    /// Fraction of stick travel to ignore around the center.
    var stickDeadZone: CGFloat {
        get { pad.stickDeadZone }
        set { pad.stickDeadZone = min(max(newValue, 0), 0.9) }
    }

    /// When true, double-tap and hold a stick to press it in (L3 / R3).
    var isStickClickEnabled: Bool {
        get { pad.isStickClickEnabled }
        set { pad.isStickClickEnabled = newValue }
    }

    /// Turns haptics off for everyone. Players also have their own switch.
    var isHapticsEnabled = true

    // MARK: Setup

    private let pad: GamepadView
    private let haptics = UIImpactFeedbackGenerator(style: .light)
    private let defaults: UserDefaults
    private let storageKey: String
    private var resignObserver: ObserverToken?

    /// - Parameters:
    ///   - style: The system to start with. If the player has already picked
    ///     one in this profile, theirs is used. To force one, set `style`.
    ///   - profile: Where the player's changes are kept. Use a different name
    ///     for each game or emulator core that needs its own layout.
    init(style: GamepadStyle = .nintendo, profile: String = "default", defaults: UserDefaults = .standard) {
        self.defaults = defaults
        storageKey = "OnScreenGamepad." + profile
        pad = GamepadView(settings: Self.load(storageKey, from: defaults) ?? GamepadSettings(style: style))
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        defaults = .standard
        storageKey = "OnScreenGamepad.default"
        pad = GamepadView(settings: Self.load(storageKey, from: defaults) ?? GamepadSettings(style: .nintendo))
        super.init(coder: coder)
    }

    /// Adds the gamepad to a view controller, filling its view edge to edge.
    func install(in parent: UIViewController) {
        parent.addChild(self)
        parent.view.addSubview(view)
        Self.pin(view, to: parent.view)
        didMove(toParent: parent)
    }

    /// Fills a display's container with a view, replacing what was there.
    func setGameView(_ gameView: UIView, on display: GameDisplay = .first) {
        let container = display == .first ? gameContainerView : secondGameContainerView
        container.subviews.forEach { $0.removeFromSuperview() }
        container.addSubview(gameView)
        Self.pin(gameView, to: container)
    }

    private static func pin(_ view: UIView, to container: UIView) {
        view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            view.topAnchor.constraint(equalTo: container.topAnchor),
            view.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
    }

    override func loadView() {
        view = pad
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        pad.onInput = { [weak self] old, new in self?.report(from: old, to: new) }
        pad.onTouch = { [weak self] in
            guard let self, self.isHapticsEnabled, self.pad.settings.isHapticsEnabled else { return }
            self.haptics.impactOccurred()
        }
        pad.onSettingsChange = { [weak self] in self?.save() }
        pad.onDone = { [weak self] in self?.isCustomizing = false }
        pad.onRename = { [weak self] label, finish in self?.askForLabel(label, finish) }

        resignObserver = ObserverToken(NotificationCenter.default.addObserver(
            forName: UIApplication.willResignActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.releaseAll() }
        })
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        releaseAll()
    }

    /// Lets go of every control, so nothing stays held down.
    func releaseAll() {
        pad.releaseAll()
    }

    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }
    override var prefersHomeIndicatorAutoHidden: Bool { true }

    // MARK: Saving and sharing

    /// The player's settings and layouts as JSON, for backup or sharing.
    func exportSettings() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(pad.settings)
    }

    /// Replaces the player's settings and layouts with exported ones.
    func importSettings(_ data: Data) throws {
        settings = try JSONDecoder().decode(GamepadSettings.self, from: data)
    }

    /// Puts every system back to its original layout and look.
    func resetAllCustomizations() {
        settings = GamepadSettings(style: style)
    }

    private func save() {
        if let data = try? JSONEncoder().encode(pad.settings) {
            defaults.set(data, forKey: storageKey)
        }
    }

    private static func load(_ key: String, from defaults: UserDefaults) -> GamepadSettings? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return (try? JSONDecoder().decode(GamepadSettings.self, from: data))?.sanitized()
    }

    // MARK: Events

    private func report(from old: GamepadState, to new: GamepadState) {
        for button in old.pressed.subtracting(new.pressed) {
            delegate?.gamepad(self, didRelease: button)
        }
        for button in new.pressed.subtracting(old.pressed) {
            delegate?.gamepad(self, didPress: button)
        }
        if old.leftStick != new.leftStick {
            delegate?.gamepad(self, didMove: .left, to: scaled(new.leftStick))
        }
        if old.rightStick != new.rightStick {
            delegate?.gamepad(self, didMove: .right, to: scaled(new.rightStick))
        }
    }

    /// Maps -1...1 on each axis to stickMinValue...stickMaxValue.
    private func scaled(_ vector: CGVector) -> CGVector {
        let low = CGFloat(stickMinValue), high = CGFloat(stickMaxValue)
        let center = (low + high) / 2, half = (high - low) / 2
        return CGVector(dx: center + vector.dx * half, dy: center + vector.dy * half)
    }

    private func askForLabel(_ current: String, _ finish: @escaping (String) -> Void) {
        let alert = UIAlertController(
            title: "Button Label",
            message: "Up to \(GamepadControl.maxLabelLength) characters",
            preferredStyle: .alert
        )
        alert.addTextField { field in
            field.text = current
            field.clearButtonMode = .whileEditing
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak alert] _ in
            finish(String((alert?.textFields?.first?.text ?? "").prefix(GamepadControl.maxLabelLength)))
        })
        present(alert, animated: true)
    }
}

/// Stops observing when it goes away.
nonisolated private final class ObserverToken {
    private let observer: NSObjectProtocol
    init(_ observer: NSObjectProtocol) { self.observer = observer }
    deinit { NotificationCenter.default.removeObserver(observer) }
}

// MARK: - Placement

/// Turns a control's anchor and distances into a position on this screen, and
/// back again when the player drags it.
private struct LayoutSpace {

    static let bottomGap: CGFloat = 4

    let bounds: CGRect
    /// The safe area, which every control stays inside.
    let area: CGRect
    let isPortrait: Bool
    let scale: CGFloat
    let marginOffset: CGFloat
    /// The y that `.bottom` distances are measured up from.
    let bottomY: CGFloat
    /// The y that `.shoulder` distances are measured down from.
    let shoulderY: CGFloat
    /// The x that `.center` distances are measured from.
    let middleX: CGFloat

    init(
        bounds: CGRect, safeArea: UIEdgeInsets, isCompactHeight: Bool, isRegularWidth: Bool,
        userScale: CGFloat, marginOffset: CGFloat, yMarginOffset: CGFloat
    ) {
        let area = bounds.inset(by: safeArea)

        let (base, isPortrait) = Self.metrics(for: area.size, marginOffset: marginOffset)
        let scale = max(base, 0.1) * userScale
        let blockHeight = (isPortrait ? LayoutBuilder.portraitHeight : LayoutBuilder.landscapeHeight) * scale
        let blockTop = area.maxY - Self.bottomGap - blockHeight

        // On a phone in landscape, the shoulder buttons go to the top of the
        // screen. Elsewhere that's out of reach, so they stay with the block.
        let shoulderTop = isCompactHeight && !isPortrait ? area.minY : blockTop

        self.bounds = bounds
        self.area = area
        self.isPortrait = isPortrait
        self.scale = scale
        self.marginOffset = marginOffset
        // Each group stops at the edge together, so its controls never bunch up.
        // Inward, they stop before running out of room or into one another.
        let headroom = max(blockTop - area.minY - 20 * scale, 0)
        let offset = max(yMarginOffset, isPortrait ? -headroom : -min(headroom, 16 * scale))
        bottomY = min(area.maxY - Self.bottomGap + offset, area.maxY)
        shoulderY = max(shoulderTop - offset, area.minY - (isPortrait ? 0 : 15) * scale)
        // On an open iPhone Duo, center on the fold rather than between the
        // uneven side insets.
        middleX = isRegularWidth ? bounds.midX : area.midX
    }

    /// Picks a scale, and whether to use the portrait layout. Narrow windows
    /// such as Split View use it too. Slightly narrow screens, such as iPhone
    /// Duo's outer display in landscape, get a tighter middle.
    private static func metrics(for size: CGSize, marginOffset: CGFloat) -> (scale: CGFloat, isPortrait: Bool) {
        let width = max(size.width + 2 * marginOffset, 1)
        let portrait = min(width / 430, size.height / 540, 1.15)
        if size.height > size.width { return (portrait, true) }

        let full = min(size.width / 780, size.height / 370, 1.35)
        if full >= 0.85 { return (full, false) }

        let tight = min(width / 690, size.height / 370, 0.94)
        if tight >= 0.75 { return (tight, false) }

        return portrait > full ? (portrait, true) : (full, false)
    }

    func size(of control: GamepadControl) -> CGSize {
        CGSize(width: control.width * scale, height: control.height * scale)
    }

    func center(of control: GamepadControl) -> CGPoint {
        let x: CGFloat
        switch control.horizontal {
        case .left: x = area.minX + control.x * scale - marginOffset
        case .center: x = middleX + control.x * scale
        case .right: x = area.maxX - control.x * scale + marginOffset
        }
        let y: CGFloat
        switch control.vertical {
        case .top: y = area.minY + control.y * scale
        case .shoulder: y = shoulderY + control.y * scale
        case .bottom: y = bottomY - control.y * scale
        }
        return clamp(CGPoint(x: x, y: y), size: size(of: control))
    }

    /// Keeps the whole control inside the safe area.
    func clamp(_ center: CGPoint, size: CGSize) -> CGPoint {
        func limit(_ value: CGFloat, _ low: CGFloat, _ high: CGFloat) -> CGFloat {
            low <= high ? min(max(value, low), high) : (low + high) / 2
        }
        return CGPoint(
            x: limit(center.x, area.minX + size.width / 2, area.maxX - size.width / 2),
            y: limit(center.y, area.minY + size.height / 2, area.maxY - size.height / 2)
        )
    }

    /// Anchors a control to whichever edges its new position is nearest, so
    /// the layout still makes sense on a screen of another size.
    func moved(_ control: GamepadControl, to center: CGPoint) -> GamepadControl {
        var control = control
        let across = (center.x - area.minX) / max(area.width, 1)
        if across < 0.36 {
            control.horizontal = .left
            control.x = (center.x - area.minX + marginOffset) / scale
        } else if across > 0.64 {
            control.horizontal = .right
            control.x = (area.maxX - center.x + marginOffset) / scale
        } else {
            control.horizontal = .center
            control.x = (center.x - middleX) / scale
        }

        let down = (center.y - area.minY) / max(area.height, 1)
        if down < 0.35 {
            control.vertical = .top
            control.y = (center.y - area.minY) / scale
        } else {
            control.vertical = .bottom
            control.y = (bottomY - center.y) / scale
        }
        return control
    }
}

// MARK: - Pad view (layout, touches and editing)

private final class GamepadView: UIView {

    /// Extra touchable margin around each control, in design points.
    private static let hitSlop: CGFloat = 10
    /// How close a dragged control gets before it lines up with another.
    private static let snapDistance: CGFloat = 5

    private enum Role {
        case buttons
        /// A stick or d-pad, by control id.
        case control(String)
    }

    private struct TrackedTouch {
        let role: Role
        var location: CGPoint
        let isStickClick: Bool
    }

    /// What undo goes back to.
    private struct Snapshot: Equatable {
        var controls: [GamepadControl]
        var placements: [GameDisplay: GameScreenPlacement]
    }

    /// What a player has selected in the editor.
    enum Selection: Equatable {
        case control(String)
        case screen(GameDisplay)
    }

    private struct Drag {
        let target: Selection
        let before: Snapshot
        let startCenter: CGPoint
        let startTouch: CGPoint
        var hasMoved = false
    }

    private struct Pinch {
        let target: Selection
        let before: Snapshot
        let startDistance: CGFloat
    }

    // MARK: Properties

    private(set) var settings: GamepadSettings
    private(set) var state = GamepadState()

    var onInput: ((GamepadState, GamepadState) -> Void)?
    var onTouch: (() -> Void)?
    var onSettingsChange: (() -> Void)?
    var onDone: (() -> Void)?
    var onRename: ((String, @escaping (String) -> Void) -> Void)?

    var marginOffset: CGFloat = 20 { didSet { setNeedsLayout() } }
    var yMarginOffset: CGFloat = 0 { didSet { setNeedsLayout() } }
    var stickDeadZone: CGFloat = 0.12
    var stickBoundary = GamepadStickBoundary.circle
    var stickTravel: CGFloat = 0.72
    var isStickClickEnabled = false

    let gameContainer = UIView()
    let secondGameContainer = UIView()
    var screenPadding: CGFloat = 8 { didSet { setNeedsLayout() } }
    var displayGap: CGFloat = 8 { didSet { setNeedsLayout() } }
    /// Where the game can go: inside the safe area, and at least the padding
    /// from every edge of the screen.
    private var paddedBounds: CGRect {
        let safe = safeAreaInsets
        let padding = min(screenPadding, min(bounds.width, bounds.height) / 4)
        return bounds.inset(by: UIEdgeInsets(
            top: max(safe.top, padding), left: max(safe.left, padding),
            bottom: max(safe.bottom, padding), right: max(safe.right, padding)
        ))
    }
    var usesSystemAspectRatio = true { didSet { setNeedsLayout() } }
    private var chosenAspectRatio: CGFloat?
    var gameAspectRatio: CGFloat? {
        get {
            usesSystemAspectRatio ? settings.style.aspectRatio(isPortrait: isPortrait) : chosenAspectRatio
        }
        set {
            chosenAspectRatio = newValue
            usesSystemAspectRatio = false
        }
    }
    var usesSystemSecondRatio = true { didSet { setNeedsLayout() } }
    private var chosenSecondRatio: CGFloat?
    var secondGameAspectRatio: CGFloat? {
        get { usesSystemSecondRatio ? settings.style.secondAspectRatio : chosenSecondRatio }
        set {
            chosenSecondRatio = newValue
            usesSystemSecondRatio = false
        }
    }
    var displayArrangement: GameDisplayArrangement = .automatic { didSet { setNeedsLayout() } }
    var isSecondDisplayEnabled = true { didSet { updateSecondDisplay() } }
    var showsSecondDisplay: Bool { isSecondDisplayEnabled && settings.style.hasSecondScreen }

    let statusLabel = UILabel()

    var menu: UIMenu? { didSet { updateMenuButtons() } }
    /// Invisible system buttons over the pad's own, which can open a menu.
    private var menuButtons: [String: UIButton] = [:]

    var isEditing = false {
        didSet {
            guard isEditing != oldValue else { return }
            releaseAll()
            endGestures()
            selection = nil
            undoStack.removeAll()
            toolbar.isHidden = !isEditing
            // The toolbar needs to be reachable with VoiceOver.
            isAccessibilityElement = !isEditing
            toolbarCenter = nil
            applyAppearance()
            refreshToolbar()
            setNeedsLayout()
        }
    }

    /// The layout on screen, for the current system and orientation.
    private(set) var controls: [GamepadControl] = []
    private var placements: [GameDisplay: GameScreenPlacement] = [:]
    /// Where the screens go before the player's changes.
    private var automaticFrames: [GameDisplay: CGRect] = [:]
    private var views: [String: ControlView] = [:]
    private var space: LayoutSpace?
    private var lastSize: CGSize = .zero
    private var isPortrait = false

    private var touches: [ObjectIdentifier: TrackedTouch] = [:]
    /// Toggle buttons that are being held on.
    private var latched: Set<String> = []
    private var felt: Set<String> = []
    private var turboTimer: Timer?
    private var isTurboPressed = true

    private(set) var selection: Selection?
    private var selectedID: String? {
        if case .control(let id) = selection { return id }
        return nil
    }
    private var selectedScreen: GameDisplay? {
        if case .screen(let display) = selection { return display }
        return nil
    }
    private var snapshot: Snapshot { Snapshot(controls: controls, placements: placements) }
    private var editTouches: [(id: ObjectIdentifier, location: CGPoint)] = []
    private var drag: Drag?
    private var pinch: Pinch?
    private var undoStack: [Snapshot] = []
    private let toolbar = EditorToolbar()
    private var toolbarCenter: CGPoint?
    private let selectionView = ShapeView()
    private let guideView = ShapeView()

    // MARK: Setup

    init(settings: GamepadSettings) {
        self.settings = settings
        super.init(frame: .zero)

        backgroundColor = .clear
        isMultipleTouchEnabled = true
        isAccessibilityElement = true
        accessibilityLabel = "Gamepad"
        accessibilityTraits = .allowsDirectInteraction

        // Added first, so the displays sit behind every control.
        for container in [gameContainer, secondGameContainer] {
            container.backgroundColor = .clear
            container.clipsToBounds = true
            addSubview(container)
        }

        statusLabel.textColor = UIColor(white: 1, alpha: 0.75)
        statusLabel.textAlignment = .center
        addSubview(statusLabel)

        selectionView.shape.strokeColor = GamepadColor.yellow.uiColor.cgColor
        selectionView.shape.lineDashPattern = [5, 4]
        guideView.shape.strokeColor = GamepadColor.yellow.uiColor.cgColor
        guideView.shape.lineWidth = 1
        selectionView.isHidden = true
        guideView.isHidden = true
        addSubview(guideView)
        addSubview(selectionView)

        toolbar.isHidden = true
        toolbar.onMove = { [weak self] center in
            self?.toolbarCenter = center
            self?.placeToolbar()
        }
        toolbar.smaller.addAction(UIAction { [weak self] _ in self?.resizeSelected(by: 1 / 1.1) }, for: .touchUpInside)
        toolbar.larger.addAction(UIAction { [weak self] _ in self?.resizeSelected(by: 1.1) }, for: .touchUpInside)
        toolbar.undo.addAction(UIAction { [weak self] _ in self?.undo() }, for: .touchUpInside)
        toolbar.done.addAction(UIAction { [weak self] _ in self?.onDone?() }, for: .touchUpInside)
        addSubview(toolbar)

        loadControls()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Settings and controls

    func changeSettings(_ change: (inout GamepadSettings) -> Void) {
        let old = settings
        change(&settings)
        guard settings != old else { return }

        if settings.style != old.style
            || settings.controls(for: settings.style, isPortrait: isPortrait) != controls
            || settings.placements(for: settings.style, isPortrait: isPortrait) != placements {
            undoStack.removeAll()
            loadControls()
        }
        applyAppearance()
        refreshToolbar()
        setNeedsLayout()
        onSettingsChange?()
    }

    private func updateSecondDisplay() {
        secondGameContainer.isHidden = !showsSecondDisplay
        if !showsSecondDisplay, selectedScreen == .second { select(nil) }
        refreshToolbar()
        setNeedsLayout()
    }

    private func loadControls() {
        releaseAll()
        endGestures()
        selection = nil
        controls = settings.controls(for: settings.style, isPortrait: isPortrait)
        placements = settings.placements(for: settings.style, isPortrait: isPortrait)
        rebuildViews()
        updateSecondDisplay()
    }

    /// Replaces the current layout with an edited one, and saves it.
    func commit(_ edited: [GamepadControl]) {
        commit(Snapshot(controls: edited, placements: placements), undoingTo: snapshot)
    }

    private func commit(_ edited: Snapshot, undoingTo previous: Snapshot) {
        if previous != edited {
            undoStack.append(previous)
            if undoStack.count > 50 { undoStack.removeFirst() }
        }
        store(edited)
    }

    func undo() {
        endGestures()
        if let previous = undoStack.popLast() { store(previous) }
    }

    private func store(_ edited: Snapshot) {
        controls = edited.controls
        placements = edited.placements
        settings.setControls(controls, for: settings.style, isPortrait: isPortrait)
        settings.setPlacements(placements, for: settings.style, isPortrait: isPortrait)
        if let selectedID, !controls.contains(where: { $0.id == selectedID }) { selection = nil }
        rebuildViews()
        refreshToolbar()
        setNeedsLayout()
        onSettingsChange?()
    }

    private func rebuildViews() {
        let ids = Set(controls.map(\.id))
        for (id, view) in views where !ids.contains(id) {
            view.removeFromSuperview()
            views[id] = nil
        }
        for control in controls {
            if let view = views[control.id], view.canShow(control) {
                view.control = control
            } else {
                views[control.id]?.removeFromSuperview()
                let view = ControlView.make(for: control)
                views[control.id] = view
                insertSubview(view, belowSubview: guideView)
            }
        }
        updateMenuButtons()
        applyAppearance()
    }

    private func updateMenuButtons() {
        let ids = menu == nil ? [] : Set(controls.filter(\.isMenuButton).map(\.id))
        for (id, button) in menuButtons where !ids.contains(id) {
            button.removeFromSuperview()
            menuButtons[id] = nil
        }
        for id in ids {
            let button = menuButtons[id] ?? UIButton(type: .system)
            if menuButtons[id] == nil {
                button.accessibilityLabel = "Menu"
                button.showsMenuAsPrimaryAction = true
                menuButtons[id] = button
                insertSubview(button, belowSubview: guideView)
            }
            button.menu = menu
        }
        setNeedsLayout()
    }

    private func applyAppearance() {
        for control in controls {
            guard let view = views[control.id] else { continue }
            let color = control.color ?? (settings.usesOriginalColors ? control.originalColor : nil) ?? .white
            view.setLook(color: color.uiColor, isFilled: settings.isFilled)
            view.alpha = settings.opacity
        }
    }

    // MARK: Layout

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0, bounds.height > 0 else { return }

        let space = LayoutSpace(
            bounds: bounds, safeArea: safeAreaInsets,
            isCompactHeight: traitCollection.verticalSizeClass == .compact,
            isRegularWidth: traitCollection.horizontalSizeClass == .regular,
            userScale: settings.scale, marginOffset: marginOffset, yMarginOffset: yMarginOffset
        )
        guard space.area.width > 0, space.area.height > 0 else { return }
        self.space = space

        // Opening, closing or rotating the device moves every control, so let
        // go of anything held rather than leave it stuck.
        if bounds.size != lastSize {
            lastSize = bounds.size
            toolbarCenter = nil
            releaseAll()
            endGestures()
        }
        if space.isPortrait != isPortrait {
            isPortrait = space.isPortrait
            undoStack.removeAll()
            loadControls()
            refreshToolbar()
        }

        for control in controls {
            guard let view = views[control.id] else { continue }
            place(view, center: space.center(of: control), size: space.size(of: control))
            let slop = Self.hitSlop * space.scale
            menuButtons[control.id]?.frame = view.frame.insetBy(dx: -slop, dy: -slop)
        }

        let fontSize = 12 * min(max(space.scale, 0.8), 1.2)
        statusLabel.font = .monospacedDigitSystemFont(ofSize: fontSize, weight: .medium)
        if drag == nil, pinch == nil { layoutGame(in: space) }
        placeStatus(in: space)
        layoutEditor()
    }

    private func place(_ view: UIView, center: CGPoint, size: CGSize) {
        view.bounds = CGRect(origin: .zero, size: size)
        view.center = center
    }

    /// The status text goes under the menu icon in landscape. In portrait it
    /// goes under the game if there's room, or over the top of it if not.
    private func placeStatus(in space: LayoutSpace) {
        let size = CGSize(width: 220, height: 18)
        var y = space.area.minY + 72 * space.scale
        if space.area.height > space.area.width {
            let game = showsSecondDisplay
                ? gameContainer.frame.union(secondGameContainer.frame) : gameContainer.frame
            let below = game.maxY + 4 + size.height / 2
            let isClear = !controls.contains {
                space.center(of: $0).y - space.size(of: $0).height / 2 < below + size.height / 2
                    && space.center(of: $0).y > game.maxY
            }
            y = isClear ? below : space.area.minY + 12
        }
        place(statusLabel, center: CGPoint(x: space.area.midX, y: y), size: size)
    }

    /// The game goes at the top in portrait, above the controls. In landscape
    /// it uses the height of the safe area, with equal space above and below,
    /// and the controls overlap its sides.
    private func layoutGame(in space: LayoutSpace) {
        let area = space.area
        let isTall = area.height > area.width
        let padded = paddedBounds
        // Whichever of the top and bottom needs more space sets both.
        let edge = max(padded.minY - bounds.minY, bounds.maxY - padded.maxY)
        var top = bounds.minY + edge
        var bottom = bounds.maxY - edge
        if isTall {
            top = padded.minY
            let tops = controls.filter { $0.vertical != .top }.map {
                space.center(of: $0).y - space.size(of: $0).height / 2
            }
            // However high the player puts a control, leave the game some room.
            bottom = max((tops.min() ?? area.maxY) - 8, area.minY + area.height * 0.25)
        }
        layoutDisplays(in: CGRect(
            x: padded.minX, y: top, width: max(padded.width, 0), height: max(bottom - top, 0)
        ), atTop: isTall)
    }

    /// Works out where the displays go: as large as fit in the space, either
    /// centered or pinned to its top. Then applies the player's changes.
    private func layoutDisplays(in space: CGRect, atTop: Bool) {
        let gap = displayGap
        let shape = settings.screenShape

        func ratio(_ chosen: CGFloat?, filling size: CGSize) -> CGFloat {
            let wanted = shape == nil ? chosen : shape?.ratio
            if let wanted, wanted.isFinite, wanted > 0 { return wanted }
            return max(size.width, 1) / max(size.height, 1)
        }
        func startY(forHeight height: CGFloat) -> CGFloat {
            atTop ? space.minY : space.midY - height / 2
        }
        /// Displays in a row, level with each other.
        func row(_ sizes: [CGSize]) -> [CGRect] {
            let total = sizes.map(\.width).reduce(0, +) + gap * CGFloat(sizes.count - 1)
            let tallest = sizes.map(\.height).max() ?? 0
            let middle = startY(forHeight: tallest) + tallest / 2
            var x = space.midX - total / 2
            return sizes.map { size in
                defer { x += size.width + gap }
                return CGRect(x: x, y: middle - size.height / 2, width: size.width, height: size.height)
            }
        }
        /// Displays one above the other.
        func column(_ sizes: [CGSize]) -> [CGRect] {
            var y = startY(forHeight: sizes.map(\.height).reduce(0, +) + gap * CGFloat(sizes.count - 1))
            return sizes.map { size in
                defer { y += size.height + gap }
                return CGRect(x: space.midX - size.width / 2, y: y, width: size.width, height: size.height)
            }
        }
        func sized(_ height: CGFloat, _ ratio: CGFloat) -> CGSize {
            CGSize(width: height * ratio, height: height)
        }

        var frames: [CGRect]
        if showsSecondDisplay {
            let half = CGSize(width: space.width, height: max((space.height - gap) / 2, 0))
            let side = CGSize(width: max((space.width - gap) / 2, 0), height: space.height)
            let top = ratio(gameAspectRatio, filling: half), bottom = ratio(secondGameAspectRatio, filling: half)
            let left = ratio(gameAspectRatio, filling: side), right = ratio(secondGameAspectRatio, filling: side)
            let stacked = min(half.height, space.width / max(top, bottom))
            let beside = min(space.height, max(space.width - gap, 0) / (left + right))

            var arrangement = settings.screenArrangement ?? displayArrangement
            if arrangement == .automatic { arrangement = stacked >= beside ? .stacked : .sideBySide }
            switch arrangement {
            case .automatic, .stacked:
                frames = column([sized(stacked, top), sized(stacked, bottom)])
            case .sideBySide:
                frames = row([sized(beside, left), sized(beside, right)])
            case .oneLarge:
                // The small one is under half the height of the large one.
                let small: CGFloat = 0.45
                let below = min(max(space.height - gap, 0) / (1 + small), space.width / max(top, bottom * small))
                let next = min(space.height, max(space.width - gap, 0) / (left + right * small))
                frames = below >= next
                    ? column([sized(below, top), sized(below * small, bottom)])
                    : row([sized(next, left), sized(next * small, right)])
            }
        } else {
            let shape = ratio(gameAspectRatio, filling: space.size)
            frames = row([sized(min(space.height, space.width / shape), shape)])
        }

        automaticFrames = Dictionary(uniqueKeysWithValues: zip(GameDisplay.allCases, frames))
        placeDisplays()
    }

    private func container(for display: GameDisplay) -> UIView {
        display == .first ? gameContainer : secondGameContainer
    }

    /// Puts each display in its automatic place, plus the player's changes,
    /// keeping it on the screen and on whole pixels.
    private func placeDisplays() {
        let pixels = max(traitCollection.displayScale, 1)
        for (display, frame) in automaticFrames {
            let placement = placements[display] ?? GameScreenPlacement()
            var scale = placement.scale
            if scale > 1 {
                let limit = paddedBounds
                let largest = min(limit.width / max(frame.width, 1), limit.height / max(frame.height, 1))
                scale = min(scale, max(largest, 1))
            }
            // Edges are rounded rather than sizes, so neighbors never overlap.
            func snap(_ value: CGFloat) -> CGFloat { (value * pixels).rounded() / pixels }
            let size = CGSize(width: frame.width * scale, height: frame.height * scale)
            let center = clampGame(CGPoint(
                x: frame.midX + placement.dx * bounds.width, y: frame.midY + placement.dy * bounds.height
            ), size: size)
            let minX = snap(center.x - size.width / 2), maxX = snap(center.x + size.width / 2)
            let minY = snap(center.y - size.height / 2), maxY = snap(center.y + size.height / 2)
            container(for: display).frame = CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        }
    }

    /// Keeps a display inside the padding and safe area.
    private func clampGame(_ center: CGPoint, size: CGSize) -> CGPoint {
        let limit = paddedBounds
        let halfWidth = min(size.width, limit.width) / 2, halfHeight = min(size.height, limit.height) / 2
        return CGPoint(
            x: min(max(center.x, limit.minX + halfWidth), limit.maxX - halfWidth),
            y: min(max(center.y, limit.minY + halfHeight), limit.maxY - halfHeight)
        )
    }

    // MARK: Hit testing

    /// Controls come first, then the game. Anything else falls through.
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard isUserInteractionEnabled, !isHidden, alpha > 0.01 else { return nil }
        if isEditing {
            return toolbar.hitTest(convert(point, to: toolbar), with: event) ?? self
        }
        if let id = buttons(at: point).first?.id, let button = menuButtons[id] { return button }
        if role(at: point) != nil { return self }

        for container in [gameContainer, secondGameContainer] {
            guard let hit = container.hitTest(convert(point, to: container), with: event) else {
                continue
            }
            // An empty part of the container only counts if it has gestures.
            if hit !== container || !(container.gestureRecognizers ?? []).isEmpty { return hit }
        }
        return nil
    }

    private func role(at point: CGPoint) -> Role? {
        if !buttons(at: point).isEmpty { return .buttons }
        for control in controls {
            guard let view = views[control.id] else { continue }
            if case .button = control.kind { continue }
            if isNear(point, view) { return .control(control.id) }
        }
        return nil
    }

    private func isNear(_ point: CGPoint, _ view: UIView) -> Bool {
        let slop = Self.hitSlop * (space?.scale ?? 1)
        // Compared with some give, since scaling can leave tiny differences.
        if abs(view.bounds.width - view.bounds.height) < 0.5 {
            return distance(point, view.center) <= view.bounds.width / 2 + slop
        }
        return view.frame.insetBy(dx: -slop, dy: -slop).contains(point)
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }

    /// The buttons under a finger. Hit areas overlap slightly, so a thumb
    /// between two action buttons presses both.
    private func buttons(at point: CGPoint) -> [GamepadControl] {
        var hits: [(control: GamepadControl, input: GamepadButton, distance: CGFloat)] = []
        for control in controls {
            guard case .button(let input) = control.kind, let view = views[control.id],
                  isNear(point, view) else { continue }
            hits.append((control, input, distance(point, view.center)))
        }
        guard let nearest = hits.min(by: { $0.distance < $1.distance }) else { return [] }
        guard nearest.input.canCombine else { return [nearest.control] }
        return hits.filter { $0.input.canCombine }.map(\.control)
    }

    // MARK: Touches

    override func touchesBegan(_ newTouches: Set<UITouch>, with event: UIEvent?) {
        if isEditing { return editBegan(newTouches) }

        for touch in newTouches {
            let location = touch.location(in: self)
            guard let role = role(at: location), isAvailable(role) else { continue }

            var isStickClick = false
            switch role {
            case .buttons:
                for control in buttons(at: location) where control.behavior == .toggle {
                    latched.formSymmetricDifference([control.id])
                }
            case .control:
                isStickClick = isStickClickEnabled && touch.tapCount >= 2
            }
            touches[ObjectIdentifier(touch)] = TrackedTouch(
                role: role, location: location, isStickClick: isStickClick
            )
        }
        updateState()
    }

    override func touchesMoved(_ movedTouches: Set<UITouch>, with event: UIEvent?) {
        if isEditing { return editMoved(movedTouches) }
        for touch in movedTouches {
            touches[ObjectIdentifier(touch)]?.location = touch.location(in: self)
        }
        updateState()
    }

    override func touchesEnded(_ endedTouches: Set<UITouch>, with event: UIEvent?) {
        remove(endedTouches)
    }

    override func touchesCancelled(_ cancelledTouches: Set<UITouch>, with event: UIEvent?) {
        remove(cancelledTouches)
    }

    private func remove(_ finished: Set<UITouch>) {
        if isEditing { return editEnded(finished) }
        for touch in finished { touches[ObjectIdentifier(touch)] = nil }
        updateState()
    }

    func releaseAll() {
        touches.removeAll()
        latched.removeAll()
        updateState()
    }

    /// Each stick and d-pad follows one finger at a time.
    private func isAvailable(_ role: Role) -> Bool {
        guard case .control(let id) = role else { return true }
        return !touches.values.contains {
            if case .control(id) = $0.role { return true }
            return false
        }
    }

    // MARK: Input state

    private func updateState() {
        var new = GamepadState()
        var pressedIDs: Set<String> = []
        var knobs: [String: CGVector] = [:]
        var directions: [String: Set<GamepadButton>] = [:]
        var feeling = latched
        var isTurboHeld = false

        for touch in touches.values {
            switch touch.role {
            case .buttons:
                for control in buttons(at: touch.location) {
                    feeling.insert(control.id)
                    switch control.behavior {
                    case .normal: pressedIDs.insert(control.id)
                    case .toggle: break
                    case .turbo:
                        isTurboHeld = true
                        if turboTimer == nil || isTurboPressed { pressedIDs.insert(control.id) }
                    }
                }

            case .control(let id):
                guard let control = controls.first(where: { $0.id == id }), let view = views[id] else { continue }
                switch control.kind {
                case .button: break
                case .dpad(let pad):
                    let held = self.directions(at: touch.location, in: view, pad: pad)
                    directions[id] = held
                    new.pressed.formUnion(held)
                    for button in held { feeling.insert(id + button.rawValue) }
                case .stick(let stick):
                    let raw = stickVector(at: touch.location, in: view)
                    // The knob stays inside its ring, whatever the boundary.
                    let length = max(hypot(raw.dx, raw.dy), 1)
                    knobs[id] = CGVector(dx: raw.dx / length, dy: raw.dy / length)
                    let value = stickValue(for: raw)
                    if stick == .left { new.leftStick = value } else { new.rightStick = value }
                    if touch.isStickClick {
                        pressedIDs.insert(id)
                        new.pressed.insert(stick == .left ? .leftStickClick : .rightStickClick)
                    }
                }
            }
        }

        pressedIDs.formUnion(latched)
        for control in controls {
            if case .button(let input) = control.kind, pressedIDs.contains(control.id) {
                new.pressed.insert(input)
            }
            views[control.id]?.show(
                isPressed: pressedIDs.contains(control.id),
                directions: directions[control.id] ?? [], knob: knobs[control.id] ?? .zero
            )
        }

        if !feeling.subtracting(felt).isEmpty { onTouch?() }
        felt = feeling
        runTurbo(isTurboHeld)

        guard new != state else { return }
        let old = state
        state = new
        onInput?(old, new)
    }

    private func runTurbo(_ isHeld: Bool) {
        if !isHeld {
            turboTimer?.invalidate()
            turboTimer = nil
            isTurboPressed = true
        } else if turboTimer == nil {
            isTurboPressed = true
            turboTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
                guard let self else { return timer.invalidate() }
                MainActor.assumeIsolated {
                    self.isTurboPressed.toggle()
                    self.updateState()
                }
            }
        }
    }

    /// Eight-way: four directions plus diagonals, 45 degrees each.
    private func directions(at point: CGPoint, in view: UIView, pad: GamepadPad) -> Set<GamepadButton> {
        let dx = point.x - view.center.x
        let dy = point.y - view.center.y
        let length = hypot(dx, dy)
        guard length > min(view.bounds.width, view.bounds.height) * 0.1 else { return [] }

        let threshold = length * 0.3827 // sin(22.5 degrees)
        let names = pad.directions
        var result: Set<GamepadButton> = []
        if dx > threshold { result.insert(names.right) }
        if dx < -threshold { result.insert(names.left) }
        if dy > threshold { result.insert(names.down) }
        if dy < -threshold { result.insert(names.up) }
        return result
    }

    /// How far the finger is from a stick's center, where 1 is full travel.
    private func stickVector(at point: CGPoint, in view: UIView) -> CGVector {
        let travel = view.bounds.width / 2 * stickTravel
        guard travel > 0 else { return .zero }
        return CGVector(dx: (point.x - view.center.x) / travel, dy: (view.center.y - point.y) / travel)
    }

    /// Applies the dead zone and boundary. The distance is limited rather than
    /// each axis, so the angle is kept past full tilt, and it's rescaled so
    /// output still runs smoothly from 0 to 1.
    private func stickValue(for vector: CGVector) -> CGVector {
        let distance = stickBoundary.magnitude(vector)
        guard distance > stickDeadZone, distance > 0 else { return .zero }
        let factor = (min(distance, 1) - stickDeadZone) / (1 - stickDeadZone) / distance
        func limit(_ value: CGFloat) -> CGFloat { min(max(value, -1), 1) }
        return CGVector(dx: limit(vector.dx * factor), dy: limit(vector.dy * factor))
    }

    // MARK: Editing: touches

    private func editBegan(_ newTouches: Set<UITouch>) {
        for touch in newTouches {
            editTouches.append((ObjectIdentifier(touch), touch.location(in: self)))
        }
        if editTouches.count == 1 {
            let location = editTouches[0].location
            if let control = control(at: location) {
                select(.control(control.id))
            } else if let display = screen(at: location) {
                // Screens are large and easy to catch by accident, so the first
                // tap only selects one, and the next touch can drag it.
                let wasSelected = selectedScreen == display
                select(.screen(display))
                if !wasSelected { return }
            } else {
                select(nil)
            }
            if let selection, let view = view(for: selection) {
                drag = Drag(target: selection, before: snapshot, startCenter: view.center, startTouch: location)
            }
        } else if editTouches.count == 2 {
            finishDrag()
            startPinch()
        }
    }

    private func editMoved(_ movedTouches: Set<UITouch>) {
        for touch in movedTouches {
            if let index = editTouches.firstIndex(where: { $0.id == ObjectIdentifier(touch) }) {
                editTouches[index].location = touch.location(in: self)
            }
        }
        if pinch != nil { updatePinch() } else { updateDrag() }
    }

    private func editEnded(_ finished: Set<UITouch>) {
        let ids = Set(finished.map(ObjectIdentifier.init))
        editTouches.removeAll { ids.contains($0.id) }
        // Lifting one finger of a pinch doesn't start a drag with the other.
        finishDrag()
        finishPinch()
    }

    /// Drops any gesture in progress without saving it.
    private func endGestures() {
        editTouches.removeAll()
        if let before = drag?.before ?? pinch?.before {
            controls = before.controls
            placements = before.placements
        }
        drag = nil
        pinch = nil
        guideView.isHidden = true
    }

    private func control(at point: CGPoint) -> GamepadControl? {
        controls.filter { control in views[control.id].map { isNear(point, $0) } ?? false }
            .min { a, b in
                guard let first = views[a.id], let second = views[b.id] else { return false }
                return distance(point, first.center) < distance(point, second.center)
            }
    }

    /// The screen under a finger, if the game is using it.
    private func screen(at point: CGPoint) -> GameDisplay? {
        GameDisplay.allCases.first { display in
            let container = container(for: display)
            let isUsed = !container.subviews.isEmpty || container.backgroundColor != .clear
            return isUsed && !container.isHidden && container.frame.contains(point)
        }
    }

    private func view(for selection: Selection) -> UIView? {
        switch selection {
        case .control(let id): return views[id]
        case .screen(let display): return container(for: display)
        }
    }

    private func updateDrag() {
        guard var current = drag, let space, let touch = editTouches.first,
              let view = view(for: current.target) else { return }

        let dx = touch.location.x - current.startTouch.x
        let dy = touch.location.y - current.startTouch.y
        // Ignore a slight wobble, so a tap only selects.
        guard current.hasMoved || hypot(dx, dy) > 4 else { return }
        current.hasMoved = true
        drag = current

        var center = CGPoint(x: current.startCenter.x + dx, y: current.startCenter.y + dy)
        center = snapped(center, moving: current.target)
        switch current.target {
        case .control(let id):
            center = space.clamp(center, size: view.bounds.size)
            guard let index = controls.firstIndex(where: { $0.id == id }) else { return }
            controls[index] = space.moved(controls[index], to: center)
            view.center = center
        case .screen(let display):
            guard let frame = automaticFrames[display] else { return }
            center = clampGame(center, size: view.bounds.size)
            var placement = placements[display] ?? GameScreenPlacement()
            placement.dx = (center.x - frame.midX) / bounds.width
            placement.dy = (center.y - frame.midY) / bounds.height
            placements[display] = placement
            placeDisplays()
        }
        layoutEditor()
    }

    private func finishDrag() {
        guard let finished = drag else { return }
        drag = nil
        guideView.isHidden = true
        if finished.hasMoved {
            commit(snapshot, undoingTo: finished.before)
        }
    }

    /// Lines a dragged control up with others nearby, or a screen up with its
    /// automatic place or the middle, and shows where.
    private func snapped(_ center: CGPoint, moving target: Selection) -> CGPoint {
        var result = center
        let path = UIBezierPath()
        let others: [CGPoint]
        switch target {
        case .control(let id):
            others = views.filter { $0.key != id }.values.map(\.center)
        case .screen(let display):
            others = [automaticFrames[display], bounds, space?.area].compactMap { $0 }
                .map { CGPoint(x: $0.midX, y: $0.midY) }
        }

        if let x = others.map(\.x).min(by: { abs($0 - center.x) < abs($1 - center.x) }),
           abs(x - center.x) < Self.snapDistance {
            result.x = x
            path.move(to: CGPoint(x: x, y: bounds.minY))
            path.addLine(to: CGPoint(x: x, y: bounds.maxY))
        }
        if let y = others.map(\.y).min(by: { abs($0 - center.y) < abs($1 - center.y) }),
           abs(y - center.y) < Self.snapDistance {
            result.y = y
            path.move(to: CGPoint(x: bounds.minX, y: y))
            path.addLine(to: CGPoint(x: bounds.maxX, y: y))
        }
        guideView.frame = bounds
        guideView.shape.path = path.cgPath
        guideView.isHidden = false
        return result
    }

    private func startPinch() {
        guard let selection else { return }
        let start = distance(editTouches[0].location, editTouches[1].location)
        pinch = Pinch(target: selection, before: snapshot, startDistance: max(start, 1))
    }

    private func updatePinch() {
        guard let pinch, editTouches.count >= 2 else { return }
        let factor = distance(editTouches[0].location, editTouches[1].location) / pinch.startDistance
        // Always from the starting size, so small errors don't add up.
        let resized = resize(pinch.target, by: factor, from: pinch.before)
        controls = resized.controls
        placements = resized.placements
        if case .screen = pinch.target {
            placeDisplays()
            layoutEditor()
        } else {
            setNeedsLayout()
        }
    }

    private func finishPinch() {
        guard let finished = pinch else { return }
        pinch = nil
        commit(snapshot, undoingTo: finished.before)
    }

    private func resize(_ target: Selection, by factor: CGFloat, from start: Snapshot) -> Snapshot {
        var result = start
        switch target {
        case .control(let id):
            if let index = result.controls.firstIndex(where: { $0.id == id }) {
                result.controls[index].resize(by: factor)
            }
        case .screen(let display):
            guard let frame = automaticFrames[display], frame.width > 0, frame.height > 0 else { break }
            // From a fifth of its automatic size up to the padding.
            let largest = max(min(paddedBounds.width / frame.width, paddedBounds.height / frame.height), 1)
            var placement = result.placements[display] ?? GameScreenPlacement()
            placement.scale = min(max(min(placement.scale, largest) * factor, 0.2), largest)
            result.placements[display] = placement
        }
        return result
    }

    // MARK: Editing: actions

    var selected: GamepadControl? {
        controls.first { $0.id == selectedID }
    }

    func select(_ new: Selection?) {
        guard new != selection else { return }
        selection = new
        refreshToolbar()
        layoutEditor()
    }

    func changeSelected(_ change: (inout GamepadControl) -> Void) {
        guard let index = controls.firstIndex(where: { $0.id == selectedID }) else { return }
        var edited = controls
        change(&edited[index])
        commit(edited)
    }

    func resizeSelected(by factor: CGFloat) {
        guard let selection else { return }
        commit(resize(selection, by: factor, from: snapshot), undoingTo: snapshot)
    }

    private func changeSelectedScreen(_ placement: GameScreenPlacement) {
        guard let selectedScreen else { return }
        var edited = snapshot
        edited.placements[selectedScreen] = placement == GameScreenPlacement() ? nil : placement
        commit(edited, undoingTo: snapshot)
    }

    /// As large as fits inside the padding, in the middle.
    private func enlargeSelectedScreen() {
        guard let selectedScreen, let frame = automaticFrames[selectedScreen],
              frame.width > 0, frame.height > 0 else { return }
        changeSelectedScreen(GameScreenPlacement(
            scale: min(paddedBounds.width / frame.width, paddedBounds.height / frame.height),
            dx: (paddedBounds.midX - frame.midX) / bounds.width,
            dy: (paddedBounds.midY - frame.midY) / bounds.height
        ))
    }

    /// The menu button always stays, so there's a way back to the editor.
    var canDeleteSelected: Bool {
        guard let selected else { return false }
        return !selected.isMenuButton || controls.filter(\.isMenuButton).count > 1
    }

    func deleteSelected() {
        guard canDeleteSelected else { return }
        commit(controls.filter { $0.id != selectedID })
    }

    func duplicateSelected() {
        guard var copy = selected, let space else { return }
        let center = space.center(of: copy)
        let offset: CGFloat = center.x > space.area.midX ? -24 : 24
        copy.id = UUID().uuidString
        copy = space.moved(copy, to: space.clamp(
            CGPoint(x: center.x + offset, y: center.y - 24), size: space.size(of: copy)
        ))
        commit(controls + [copy])
        select(.control(copy.id))
    }

    /// Adds a control in the middle of the screen, and selects it.
    func add(_ kind: GamepadControl.Kind) {
        guard let space else { return }
        var control = GamepadControl(
            id: UUID().uuidString, kind: kind,
            horizontal: .center, vertical: .bottom, x: 0, y: 0, width: 56, height: 56
        )
        switch kind {
        case .button(let button):
            control.label = settings.style.label(for: button)
            if !button.canCombine { (control.width, control.height) = (38, 38) }
        case .dpad:
            control.shape = .cross
            (control.width, control.height) = (120, 120)
        case .stick:
            (control.width, control.height) = (112, 112)
        }
        control = space.moved(control, to: CGPoint(x: space.area.midX, y: space.area.midY))
        commit(controls + [control])
        select(.control(control.id))
    }

    func resetLayout() {
        commit(Snapshot(
            controls: settings.style.controls(isPortrait: isPortrait), placements: [:]
        ), undoingTo: snapshot)
    }

    // MARK: Editing: toolbar

    private func layoutEditor() {
        toolbar.isHidden = !isEditing
        guard isEditing else {
            selectionView.isHidden = true
            guideView.isHidden = true
            return
        }
        placeToolbar()
        if let selection, let view = view(for: selection) {
            selectionView.isHidden = false
            // Inside the edge of a screen, which may reach the display's edge.
            let margin: CGFloat = selectedScreen == nil ? -6 : 3
            selectionView.frame = view.frame.insetBy(dx: margin, dy: margin)
            selectionView.shape.path = UIBezierPath(
                roundedRect: selectionView.bounds, cornerRadius: 8
            ).cgPath
        } else {
            selectionView.isHidden = true
        }
    }

    private func placeToolbar() {
        guard let space else { return }
        let size = CGSize(width: min(EditorToolbar.width, space.area.width), height: EditorToolbar.height)
        let start = CGPoint(x: space.area.midX, y: space.area.minY + (space.isPortrait ? 60 : 100))
        place(toolbar, center: space.clamp(toolbarCenter ?? start, size: size), size: size)
    }

    private func refreshToolbar() {
        guard isEditing else { return }
        toolbar.system.menu = systemMenu()
        toolbar.settings.menu = settingsMenu()
        toolbar.add.menu = addMenu()
        toolbar.control.menu = controlMenu()
        toolbar.smaller.isEnabled = selection != nil
        toolbar.larger.isEnabled = selection != nil
        toolbar.control.isEnabled = selection != nil
        toolbar.undo.isEnabled = !undoStack.isEmpty
    }

    private func option(_ title: String, isOn: Bool = false, _ handler: @escaping (GamepadView) -> Void) -> UIAction {
        UIAction(title: title, state: isOn ? .on : .off) { [weak self] _ in
            if let self { handler(self) }
        }
    }

    private func systemMenu() -> UIMenu {
        UIMenu(title: "System", children: GamepadStyle.menuGroups.map { group in
            UIMenu(title: group.title, options: .displayInline, children: group.styles.map { style in
                option(style.name, isOn: style == settings.style) { $0.changeSettings { $0.style = style } }
            })
        })
    }

    private func settingsMenu() -> UIMenu {
        func percent(_ value: CGFloat) -> String { "\(Int((value * 100).rounded()))%" }
        let opacities: [CGFloat] = [0.2, 0.4, 0.6, 0.8, 1]
        let scales: [CGFloat] = [0.7, 0.8, 0.9, 1, 1.1, 1.2]
        var screenMenus = [UIMenu(title: "Screen Shape", children:
            [option("Original", isOn: settings.screenShape == nil) { $0.changeSettings { $0.screenShape = nil } }]
            + GameScreenShape.allCases.map { shape in
                option(shape.name, isOn: settings.screenShape == shape) { $0.changeSettings { $0.screenShape = shape } }
            }
        )]
        if showsSecondDisplay {
            let current = settings.screenArrangement ?? displayArrangement
            screenMenus.append(UIMenu(title: "Screen Arrangement", children: GameDisplayArrangement.allCases.map { choice in
                option(choice.name, isOn: current == choice) { $0.changeSettings { $0.screenArrangement = choice } }
            }))
        }
        return UIMenu(title: "Settings", children: screenMenus + [
            UIMenu(title: "Opacity", children: opacities.map { value in
                option(percent(value), isOn: abs(settings.opacity - value) < 0.01) { $0.changeSettings { $0.opacity = value } }
            }),
            UIMenu(title: "Size of All Controls", children: scales.map { value in
                option(percent(value), isOn: abs(settings.scale - value) < 0.01) { $0.changeSettings { $0.scale = value } }
            }),
            option("Original Colors", isOn: settings.usesOriginalColors) { $0.changeSettings { $0.usesOriginalColors.toggle() } },
            option("Filled Buttons", isOn: settings.isFilled) { $0.changeSettings { $0.isFilled.toggle() } },
            option("Haptics", isOn: settings.isHapticsEnabled) { $0.changeSettings { $0.isHapticsEnabled.toggle() } },
            UIAction(title: "Reset This Layout", attributes: .destructive) { [weak self] _ in self?.resetLayout() }
        ])
    }

    private func buttonMenus(
        isOn: @escaping (GamepadButton) -> Bool, _ handler: @escaping (GamepadView, GamepadButton) -> Void
    ) -> [UIMenu] {
        GamepadButton.menuGroups.map { group in
            UIMenu(title: group.title, children: group.buttons.map { button in
                let label = settings.style.label(for: button)
                return option("\(button.name)  (\(label))", isOn: isOn(button)) { handler($0, button) }
            })
        }
    }

    private func addMenu() -> UIMenu {
        UIMenu(title: "Add", children: [
            UIMenu(title: "Button", children: buttonMenus(isOn: { _ in false }) { $0.add(.button($1)) }),
            option("D-pad") { $0.add(.dpad(.main)) },
            option("Second D-pad") { $0.add(.dpad(.second)) },
            option("Left Stick") { $0.add(.stick(.left)) },
            option("Right Stick") { $0.add(.stick(.right)) }
        ])
    }

    private func controlMenu() -> UIMenu {
        if selectedScreen != nil {
            return UIMenu(title: "Screen", children: [
                option("Fill the Display") { $0.enlargeSelectedScreen() },
                option("Reset Position and Size") { $0.changeSelectedScreen(GameScreenPlacement()) }
            ])
        }
        guard let selected else { return UIMenu(title: "Control", children: []) }
        var items: [UIMenuElement] = []

        func shapes(_ choices: [(String, GamepadControl.Shape)]) -> UIMenu {
            UIMenu(title: "Shape", children: choices.map { name, shape in
                option(name, isOn: selected.shape == shape) { $0.changeSelected { $0.shape = shape } }
            })
        }

        switch selected.kind {
        case .button(let current):
            // The last menu button can't be given another job.
            if canDeleteSelected {
                items.append(UIMenu(title: "Input", children: buttonMenus(isOn: { $0 == current }) { pad, button in
                    let label = pad.settings.style.label(for: button)
                    pad.changeSelected {
                        $0.kind = .button(button)
                        $0.label = label
                    }
                }))
            }
            items.append(option("Label…") { pad in
                pad.onRename?(pad.selected?.label ?? "") { [weak pad] text in
                    pad?.changeSelected { $0.label = text }
                }
            })
            items.append(shapes([("Round", .round), ("Square", .square), ("No Outline", .plain)]))
            items.append(option("Wider") { $0.changeSelected { $0.width = min($0.width * 1.15, GamepadControl.sizeRange.upperBound) } })
            items.append(option("Narrower") { $0.changeSelected { $0.width = max($0.width / 1.15, GamepadControl.sizeRange.lowerBound) } })
            if !selected.isMenuButton {
                let behaviors: [(String, GamepadControl.Behavior)] = [
                    ("Normal", .normal), ("Tap to Hold", .toggle), ("Turbo", .turbo)
                ]
                items.append(UIMenu(title: "Behavior", children: behaviors.map { name, behavior in
                    option(name, isOn: selected.behavior == behavior) { $0.changeSelected { $0.behavior = behavior } }
                }))
            }
        case .dpad(let current):
            items.append(UIMenu(title: "Input", children: [
                option("D-pad", isOn: current == .main) { $0.changeSelected { $0.kind = .dpad(.main) } },
                option("Second Pad", isOn: current == .second) { $0.changeSelected { $0.kind = .dpad(.second) } }
            ]))
            items.append(shapes([("Cross", .cross), ("Disc", .disc)]))
        case .stick(let current):
            items.append(UIMenu(title: "Input", children: [
                option("Left Stick", isOn: current == .left) { $0.changeSelected { $0.kind = .stick(.left) } },
                option("Right Stick", isOn: current == .right) { $0.changeSelected { $0.kind = .stick(.right) } }
            ]))
        }

        items.append(UIMenu(title: "Color", children:
            [option("Default", isOn: selected.color == nil) { $0.changeSelected { $0.color = nil } }]
            + GamepadColor.allCases.map { color in
                option(color.rawValue.capitalized, isOn: selected.color == color) { $0.changeSelected { $0.color = color } }
            }
        ))
        items.append(option("Duplicate") { $0.duplicateSelected() })
        items.append(UIAction(
            title: "Delete", attributes: canDeleteSelected ? .destructive : .disabled
        ) { [weak self] _ in self?.deleteSelected() })
        return UIMenu(title: "Control", children: items)
    }
}

// MARK: - Editor toolbar

private final class EditorToolbar: UIView {

    static let width: CGFloat = 350
    static let height: CGFloat = 48

    var onMove: ((CGPoint) -> Void)?

    let system = EditorToolbar.button("gamecontroller", "System", hasMenu: true)
    let settings = EditorToolbar.button("gearshape", "Settings", hasMenu: true)
    let add = EditorToolbar.button("plus.circle", "Add control", hasMenu: true)
    let smaller = EditorToolbar.button("minus.magnifyingglass", "Make smaller")
    let larger = EditorToolbar.button("plus.magnifyingglass", "Make larger")
    let control = EditorToolbar.button("slider.horizontal.3", "Change selection", hasMenu: true)
    let undo = EditorToolbar.button("arrow.uturn.backward", "Undo")
    let done = EditorToolbar.button("checkmark", "Done")

    private let grip = UIImageView(image: UIImage(systemName: "line.3.horizontal"))
    private let stack = UIStackView()
    private var grabOffset: CGPoint = .zero

    init() {
        super.init(frame: .zero)
        backgroundColor = UIColor(white: 0.16, alpha: 0.95)
        layer.cornerRadius = 14
        grip.tintColor = UIColor(white: 1, alpha: 0.5)
        grip.contentMode = .center
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        for button in [system, settings, add, smaller, larger, control, undo, done] {
            stack.addArrangedSubview(button)
        }
        done.tintColor = GamepadColor.yellow.uiColor
        addSubview(grip)
        addSubview(stack)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private static func button(_ symbol: String, _ name: String, hasMenu: Bool = false) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: symbol), for: .normal)
        button.tintColor = GamepadColor.white.uiColor
        button.accessibilityLabel = name
        button.showsMenuAsPrimaryAction = hasMenu
        return button
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        grip.frame = CGRect(x: 4, y: 0, width: 24, height: bounds.height)
        stack.frame = CGRect(x: 30, y: 0, width: max(bounds.width - 34, 0), height: bounds.height)
    }

    // Dragging the handle moves the toolbar out of the way.

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let superview, let point = touches.first?.location(in: superview) else { return }
        grabOffset = CGPoint(x: center.x - point.x, y: center.y - point.y)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let superview, let point = touches.first?.location(in: superview) else { return }
        onMove?(CGPoint(x: point.x + grabOffset.x, y: point.y + grabOffset.y))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {}
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {}
}

// MARK: - Drawing

/// A view backed by a shape layer, so fills change instantly, not with a fade.
private class ShapeView: UIView {

    override class var layerClass: AnyClass { CAShapeLayer.self }
    var shape: CAShapeLayer { layer as! CAShapeLayer }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        shape.fillColor = UIColor.clear.cgColor
        shape.strokeColor = UIColor.white.cgColor
        shape.lineWidth = 1.5
        shape.lineCap = .round
        shape.lineJoin = .round
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

/// The look shared by every control: a thin light outline over a dark tint, so
/// it shows up on any picture, turning solid while pressed.
private enum Look {
    static let outline = UIColor(white: 1, alpha: 0.7)
    static let backing = UIColor(white: 0, alpha: 0.3)
    static let glyphWidth: CGFloat = 2
    /// Marks and text on a pressed control.
    static let pressedGlyph = UIColor(white: 0.08, alpha: 1)
}

/// Draws one control. Subclasses draw each kind.
private class ControlView: ShapeView {

    /// How far a stick's knob is drawn from the center at full tilt, as a
    /// fraction of the stick's width.
    static let knobTravel: CGFloat = 0.36

    static func make(for control: GamepadControl) -> ControlView {
        switch control.kind {
        case .button: return ButtonView(control: control)
        case .dpad: return DPadView(control: control)
        case .stick: return StickView(control: control)
        }
    }

    var control: GamepadControl {
        didSet { if control != oldValue { setNeedsLayout() } }
    }
    fileprivate(set) var color = GamepadColor.white.uiColor
    fileprivate(set) var isFilled = false

    var idleFill: UIColor { isFilled ? color.withAlphaComponent(0.3) : Look.backing }
    var pressedFill: UIColor { color.withAlphaComponent(0.92) }

    init(control: GamepadControl) {
        self.control = control
        super.init(frame: .zero)
        shape.strokeColor = Look.outline.cgColor
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func canShow(_ other: GamepadControl) -> Bool {
        switch (control.kind, other.kind) {
        case (.button, .button), (.dpad, .dpad), (.stick, .stick): return true
        default: return false
        }
    }

    func setLook(color: UIColor, isFilled: Bool) {
        self.color = color
        self.isFilled = isFilled
        shape.fillColor = idleFill.cgColor
        setNeedsLayout()
    }

    func show(isPressed: Bool, directions: Set<GamepadButton>, knob: CGVector) {}
}

private final class ButtonView: ControlView {

    private let label = UILabel()
    private let icon = ShapeView()
    private var isPressed = false

    override init(control: GamepadControl) {
        super.init(control: control)
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.3
        label.baselineAdjustment = .alignCenters
        icon.shape.lineWidth = Look.glyphWidth
        addSubview(label)
        addSubview(icon)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setLook(color: UIColor, isFilled: Bool) {
        super.setLook(color: color, isFilled: isFilled)
        updateColors()
    }

    override func show(isPressed: Bool, directions: Set<GamepadButton>, knob: CGVector) {
        guard isPressed != self.isPressed else { return }
        self.isPressed = isPressed
        updateColors()
    }

    private func updateColors() {
        let isPlain = control.shape == .plain
        let glyph = isPressed ? Look.pressedGlyph : color
        shape.fillColor = (isPressed ? pressedFill : (isPlain ? .clear : idleFill)).cgColor
        shape.strokeColor = (isPlain ? UIColor.clear : Look.outline).cgColor
        label.textColor = glyph
        icon.shape.strokeColor = glyph.cgColor
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let short = min(bounds.width, bounds.height)
        let radius = control.shape == .square ? short * 0.22 : short / 2
        shape.path = UIBezierPath(roundedRect: bounds, cornerRadius: radius).cgPath
        updateColors()

        icon.frame = bounds
        let drawing = Self.icon(control.label, in: bounds)
        icon.shape.path = drawing?.cgPath
        label.text = drawing == nil ? control.label : nil
        label.frame = bounds.insetBy(dx: bounds.width * 0.13, dy: 0)
        // Wide buttons get slightly smaller text, to match the round ones.
        let isWide = bounds.width > bounds.height * 1.25
        label.font = Self.font(ofSize: short * (isWide ? 0.38 : 0.44))
    }

    private static func font(ofSize size: CGFloat) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: .medium)
        guard let rounded = base.fontDescriptor.withDesign(.rounded) else { return base }
        return UIFont(descriptor: rounded, size: size)
    }

    /// The line drawing for a symbol, or nil for ordinary text.
    private static func icon(_ label: String, in rect: CGRect) -> UIBezierPath? {
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let u = min(rect.width, rect.height)
        let path = UIBezierPath()

        func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
            path.move(to: CGPoint(x: c.x + x1 * u, y: c.y + y1 * u))
            path.addLine(to: CGPoint(x: c.x + x2 * u, y: c.y + y2 * u))
        }

        switch label {
        case "△":
            line(0, -0.23, 0.22, 0.15)
            path.addLine(to: CGPoint(x: c.x - 0.22 * u, y: c.y + 0.15 * u))
            path.close()
        case "○":
            return UIBezierPath(arcCenter: c, radius: 0.2 * u, startAngle: 0, endAngle: 2 * .pi, clockwise: true)
        case "✕":
            line(-0.17, -0.17, 0.17, 0.17)
            line(-0.17, 0.17, 0.17, -0.17)
        case "□":
            return UIBezierPath(rect: CGRect(x: c.x - 0.18 * u, y: c.y - 0.18 * u, width: 0.36 * u, height: 0.36 * u))
        case "−", "-":
            line(-0.18, 0, 0.18, 0)
        case "+":
            line(-0.18, 0, 0.18, 0)
            line(0, -0.18, 0, 0.18)
        case "≡":
            line(-0.18, -0.13, 0.18, -0.13)
            line(-0.18, 0, 0.18, 0)
            line(-0.18, 0.13, 0.18, 0.13)
        case "▷", "◁":
            // Nudged off center, so the triangle looks centered.
            let side: CGFloat = label == "▷" ? 1 : -1
            line(0.19 * side, 0, -0.11 * side, -0.17)
            path.addLine(to: CGPoint(x: c.x - 0.11 * side * u, y: c.y + 0.17 * u))
            path.close()
        case "▭":
            return UIBezierPath(
                roundedRect: CGRect(x: c.x - 0.2 * u, y: c.y - 0.11 * u, width: 0.4 * u, height: 0.22 * u),
                cornerRadius: 0.04 * u
            )
        default:
            return nil
        }
        return path
    }
}

private final class StickView: ControlView {

    private let knob = ShapeView()
    private var value: CGVector = .zero

    override init(control: GamepadControl) {
        super.init(control: control)
        addSubview(knob)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setLook(color: UIColor, isFilled: Bool) {
        super.setLook(color: color, isFilled: isFilled)
        knob.shape.strokeColor = color.withAlphaComponent(0.85).cgColor
        knob.shape.fillColor = knobFill(isPressed: false).cgColor
    }

    override func show(isPressed: Bool, directions: Set<GamepadButton>, knob position: CGVector) {
        if position != value {
            value = position
            placeKnob()
        }
        knob.shape.fillColor = knobFill(isPressed: isPressed).cgColor
    }

    /// The knob brightens as soon as it moves, and turns solid when clicked.
    private func knobFill(isPressed: Bool) -> UIColor {
        isPressed ? pressedFill : color.withAlphaComponent(value == .zero ? 0.18 : 0.5)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        shape.path = UIBezierPath(ovalIn: bounds).cgPath
        let size = bounds.width * 0.46
        knob.bounds = CGRect(x: 0, y: 0, width: size, height: size)
        knob.shape.path = UIBezierPath(ovalIn: knob.bounds).cgPath
        placeKnob()
    }

    private func placeKnob() {
        let travel = bounds.width * Self.knobTravel
        knob.center = CGPoint(x: bounds.midX + value.dx * travel, y: bounds.midY - value.dy * travel)
    }
}

private final class DPadView: ControlView {

    /// Highlights and arrows, in the order up, down, left, right.
    private let arms = [ShapeView(), ShapeView(), ShapeView(), ShapeView()]
    private let arrows = [ShapeView(), ShapeView(), ShapeView(), ShapeView()]
    private var held: Set<GamepadButton> = []

    override init(control: GamepadControl) {
        super.init(control: control)
        for view in arms + arrows {
            view.shape.strokeColor = UIColor.clear.cgColor
            addSubview(view)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func setLook(color: UIColor, isFilled: Bool) {
        super.setLook(color: color, isFilled: isFilled)
        updateColors()
    }

    override func show(isPressed: Bool, directions: Set<GamepadButton>, knob: CGVector) {
        guard directions != held else { return }
        held = directions
        updateColors()
    }

    private func updateColors() {
        guard case .dpad(let pad) = control.kind else { return }
        let names = pad.directions
        for (index, name) in [names.up, names.down, names.left, names.right].enumerated() {
            let isHeld = held.contains(name)
            arms[index].shape.fillColor = (isHeld ? pressedFill : UIColor.clear).cgColor
            arrows[index].shape.fillColor = (isHeld ? Look.pressedGlyph : color.withAlphaComponent(0.85)).cgColor
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = bounds.width
        let near = size / 3
        let far = size * 2 / 3
        let outer = size * 0.085

        let isDisc = control.shape == .disc
        shape.path = isDisc ? UIBezierPath(ovalIn: bounds).cgPath : Self.cross(size: size)

        let frames = [
            CGRect(x: near, y: 0, width: near, height: near), CGRect(x: near, y: far, width: near, height: near),
            CGRect(x: 0, y: near, width: near, height: near), CGRect(x: far, y: near, width: near, height: near)
        ]
        let corners: [UIRectCorner] = [
            [.topLeft, .topRight], [.bottomLeft, .bottomRight], [.topLeft, .bottomLeft], [.topRight, .bottomRight]
        ]
        let ways: [(dx: CGFloat, dy: CGFloat)] = [(0, -1), (0, 1), (-1, 0), (1, 0)]
        for index in 0..<4 {
            let arm = arms[index]
            // On a disc, the highlight is a dot under the direction's arrow.
            arm.frame = isDisc ? frames[index].insetBy(dx: near * 0.12, dy: near * 0.12) : frames[index]
            arm.shape.path = isDisc
                ? UIBezierPath(ovalIn: arm.bounds).cgPath
                : UIBezierPath(roundedRect: arm.bounds, byRoundingCorners: corners[index],
                               cornerRadii: CGSize(width: outer, height: outer)).cgPath
            arrows[index].frame = frames[index]
            arrows[index].shape.path = Self.arrow(size: near, dx: ways[index].dx, dy: ways[index].dy)
        }
        updateColors()
    }

    /// A small solid triangle in the middle of an arm, pointing outward.
    private static func arrow(size: CGFloat, dx: CGFloat, dy: CGFloat) -> CGPath {
        let path = CGMutablePath()
        let middle = size / 2
        let tip = size * 0.15
        let base = size * 0.1
        let half = size * 0.17
        path.move(to: CGPoint(x: middle + dx * tip, y: middle + dy * tip))
        path.addLine(to: CGPoint(x: middle - dx * base - dy * half, y: middle - dy * base + dx * half))
        path.addLine(to: CGPoint(x: middle - dx * base + dy * half, y: middle - dy * base - dx * half))
        path.closeSubpath()
        return path
    }

    private static func cross(size: CGFloat) -> CGPath {
        let near = size / 3
        let far = size * 2 / 3
        let outer = size * 0.085
        let inner = size * 0.035

        // Corners clockwise from the top arm's left corner.
        let corners: [(point: CGPoint, radius: CGFloat)] = [
            (CGPoint(x: near, y: 0), outer), (CGPoint(x: far, y: 0), outer),
            (CGPoint(x: far, y: near), inner),
            (CGPoint(x: size, y: near), outer), (CGPoint(x: size, y: far), outer),
            (CGPoint(x: far, y: far), inner),
            (CGPoint(x: far, y: size), outer), (CGPoint(x: near, y: size), outer),
            (CGPoint(x: near, y: far), inner),
            (CGPoint(x: 0, y: far), outer), (CGPoint(x: 0, y: near), outer),
            (CGPoint(x: near, y: near), inner)
        ]
        let outline = CGMutablePath()
        outline.move(to: CGPoint(x: size / 2, y: 0))
        for i in 1...corners.count {
            let corner = corners[i % corners.count]
            let next = corners[(i + 1) % corners.count]
            outline.addArc(tangent1End: corner.point, tangent2End: next.point, radius: corner.radius)
        }
        outline.closeSubpath()
        return outline
    }
}
