//
//  WhatsNewController.swift
//  Folium
//
//  Created by Jarrod Norwell on 27/9/2026.
//

import Foundation
import ExtensionsKit
import FontKit
import OnboardingKit
import UIKit

enum WhatsNewStatus : String {
    case added = "Added"
    case changed = "Changed"
    case fixed = "Fixed"
    case removed = "Removed"
    case updated = "Updated"
    
    var color: UIColor {
        switch self {
        case .added:
            UIColor.systemGreen
        case .changed:
            UIColor.systemIndigo
        case .fixed:
            UIColor.systemBlue
        case .removed:
            UIColor.systemRed
        case .updated:
            UIColor.systemOrange
        }
    }
    
    var image: UIImage? {
        switch self {
        case .added:
            UIImage(systemName: "plus.circle")
        case .changed:
            UIImage(systemName: "arrow.right.circle")
        case .fixed:
            UIImage(systemName: "checkmark.circle")
        case .removed:
            UIImage(systemName: "xmark.circle")
        case .updated:
            UIImage(systemName: "arrow.up.circle")
        }
    }
}

class WhatsNewController : OBControllerWithList {
    init() {
        let textFont: UIFont = .regular(from: .compatibleExtraLargeTitle)
        
        let image: UIImage? = UIImage(systemName: "sparkles")
        
        let textConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                       color: .label,
                                                                       font: textFont,
                                                                       text: "What's New")
        
        let secondaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                color: .secondaryLabel,
                                                                                font: UIFont.regular(from: .body),
                                                                                text: "What's new in the latest version of Folium")
        
        let buttons: [(UIButton.Configuration, @MainActor (UIViewController) async -> Void)] = [
            (UIButton.Configuration.configuration(.large, .capsule, nil, "Continue"), { controller in
                UserDefaults.standard.set(true, forKey: "folium.2.4.4.whatsNewComplete")
                
                controller.dismiss(animated: true)
            })
        ]
        
        let cells: [String : [CellConfiguration]] = [
            "Application" : [
                CellConfiguration(image: WhatsNewStatus.changed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "App Icon"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.changed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.changed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Changed the App Icon to a simpler design whilst keeping the familiar leaf icon")
                    )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "iPhone Duo"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added support for iPhone Duo allowing users to navigate and play more comfortably")
                    ))
            ],
            "Emulation" : [
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "MesenCE"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added load and save states to all MesenCE based systems with 3 slots available by default and 5 slots available with Extra Features")
                    )),
                CellConfiguration(image: WhatsNewStatus.fixed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "MesenCE"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.fixed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.fixed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Fixed an audio issue for all MesenCE based systems which resulted in malformed audio being played after emulation stopped")
                    )),
                CellConfiguration(image: WhatsNewStatus.fixed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Nintendo DS"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.fixed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.fixed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Fixed an audio issue which would result in constant crackling when emulating\n\nFixed an issue with overlapping code which resulted in the emulation crashing")
                    ))
            ],
            "Miscellaneous" : [
                CellConfiguration(image: WhatsNewStatus.changed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Settings"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.changed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.changed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Rewrote Settings and SettingsKit in its entirety significantly improving how each setting is displayed and handled\n\nAlmost all settings are hot-toggleable\n\nSettings are now sorted in better sections")
                    ))
            ],
            "Settings" : [
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "WonderSwan"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added the remaining settings for the WonderSwan system now completing its full settings set")
                    )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Nintendo DS"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added a handful of previously unavailable settings adding more customisation options to the system")
                    ))
            ],
            "Systems" : [
                CellConfiguration(image: WhatsNewStatus.updated.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "MesenCE"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.updated.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.updated.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Updated MesenCE to the latest version pulling in its additions, changes, fixes, etc")
                    )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "PC Engine"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added support for PC Engine via MesenCE with full support for its settings set and support for one of its two controller types")
                    )),
                CellConfiguration(image: WhatsNewStatus.updated.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "PlayStation 1"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.updated.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.updated.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Updated to the latest version of my fork of Avocado pulling in its additions, changes, fixes, etc")
                    ))
            ]
        ]
        
        let configuration: OBControllerWithListConfiguration = OBControllerWithListConfiguration(image: image,
                                                                                                 textConfiguration: textConfiguration,
                                                                                                 secondaryConfiguration: secondaryTextConfiguration,
                                                                                                 tertiaryConfiguration: nil,
                                                                                                 buttons: buttons,
                                                                                                 cells: cells)
        super.init(configuration: configuration)
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

