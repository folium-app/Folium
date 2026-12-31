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
                UserDefaults.standard.set(true, forKey: "folium.2.6.16.whatsNewComplete")
                
                let presenting = controller.presentingViewController
                controller.dismiss(animated: true) {
                    if let presenting {
                        let fontPackageController = FontsPackageController(presenting, { controller in
                            let firmwarePackageController = FirmwarePackageController(presenting, { controller in
                                let preinstallPackageController = PreInstallPackageController(presenting, { controller in
                                    let firmwarePackageController = RPCS3FirmwarePackageController(presenting, { controller in
                                        controller.dismiss(animated: true)
                                    })
                                    firmwarePackageController.modalPresentationStyle = .fullScreen
                                    
                                    controller.presentingViewController?.dismiss(animated: true)
                                    presenting.present(firmwarePackageController, animated: true)
                                })
                                preinstallPackageController.modalPresentationStyle = .fullScreen
                                
                                controller.presentingViewController?.dismiss(animated: true)
                                presenting.present(preinstallPackageController, animated: true)
                            })
                            firmwarePackageController.modalPresentationStyle = .fullScreen
                            
                            controller.presentingViewController?.dismiss(animated: true)
                            presenting.present(firmwarePackageController, animated: true)
                        })
                        fontPackageController.modalPresentationStyle = .fullScreen
                        
                        controller.presentingViewController?.dismiss(animated: true)
                        presenting.present(fontPackageController, animated: true)
                    }
                }
            })
        ]
        
        let cells: [String : [CellConfiguration]] = [
            "Emulation" : [
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                    LabelConfiguration(alignment: .left, color: .label, font: .regular(from: .headline), text: "On-Screen Controller"),
                    LabelConfiguration(alignment: .left, color: WhatsNewStatus.added.color, font: .regular(from: .subheadline), text: WhatsNewStatus.added.rawValue),
                    LabelConfiguration(alignment: .left, color: .secondaryLabel, font: .regular(from: .subheadline),
                                       text: "Added an all-new on-screen controller for a handful of systems providing a better gameplay experience\n\nGo to Settings to pick between the on-screen controller types")
                ))
            ],
            "Systems" : [
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                    LabelConfiguration(alignment: .left, color: .label, font: .regular(from: .headline), text: "Nintendo Switch"),
                    LabelConfiguration(alignment: .left, color: WhatsNewStatus.added.color, font: .regular(from: .subheadline), text: WhatsNewStatus.added.rawValue),
                    LabelConfiguration(alignment: .left, color: .secondaryLabel, font: .regular(from: .subheadline), text: "Added JIT-less, performant Nintendo Switch emulation via a forked, modified and open-sourced version of Yuzu")
                )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                    LabelConfiguration(alignment: .left, color: .label, font: .regular(from: .headline), text: "PlayStation 3"),
                    LabelConfiguration(alignment: .left, color: WhatsNewStatus.added.color, font: .regular(from: .subheadline), text: WhatsNewStatus.added.rawValue),
                    LabelConfiguration(alignment: .left, color: .secondaryLabel, font: .regular(from: .subheadline), text: "Added JIT-less, performant PlayStation 3 emulation via a forked, modified and open-sourced version of RPCS3")
                )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                    LabelConfiguration(alignment: .left, color: .label, font: .regular(from: .headline), text: "PlayStation Portable"),
                    LabelConfiguration(alignment: .left, color: WhatsNewStatus.added.color, font: .regular(from: .subheadline), text: WhatsNewStatus.added.rawValue),
                    LabelConfiguration(alignment: .left, color: .secondaryLabel, font: .regular(from: .subheadline), text: "Added JIT-less, performant PlayStation Portable emulation via a forked, modified and open-sourced version of PPSSPP")
                )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                    LabelConfiguration(alignment: .left, color: .label, font: .regular(from: .headline), text: "PlayStation Vita"),
                    LabelConfiguration(alignment: .left, color: WhatsNewStatus.added.color, font: .regular(from: .subheadline), text: WhatsNewStatus.added.rawValue),
                    LabelConfiguration(alignment: .left, color: .secondaryLabel, font: .regular(from: .subheadline), text: "Added JIT-less, performant PlayStation Vita emulation via a forked, modified and open-sourced version of Vita3K")
                )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                    LabelConfiguration(alignment: .left, color: .label, font: .regular(from: .headline), text: "Nintendo Wii U"),
                    LabelConfiguration(alignment: .left, color: WhatsNewStatus.added.color, font: .regular(from: .subheadline), text: WhatsNewStatus.added.rawValue),
                    LabelConfiguration(alignment: .left, color: .secondaryLabel, font: .regular(from: .subheadline), text: "Added JIT-less, performant Wii U emulation via a forked, modified and open-sourced version of Cemu")
                )),
                CellConfiguration(image: WhatsNewStatus.updated.image, labels: (
                    LabelConfiguration(alignment: .left, color: .label, font: .regular(from: .headline), text: "PlayStation 1"),
                    LabelConfiguration(alignment: .left, color: WhatsNewStatus.updated.color, font: .regular(from: .subheadline), text: WhatsNewStatus.updated.rawValue),
                    LabelConfiguration(alignment: .left, color: .secondaryLabel, font: .regular(from: .subheadline),
                                       text: "Updated the PlayStation 1 emulation system to the latest version of Avocado which include an all-new Metal renderer, PGXP enhancements, upscaling support and more")
                )),
            ]
            
            
            /*
            "Application" : [
                CellConfiguration(image: WhatsNewStatus.changed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Library"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.changed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.changed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Changed how cells and games are handled improving performance and significantly reducing code")
                    ))
            ],
            "Emulation" : [
                CellConfiguration(image: WhatsNewStatus.changed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Nintendo 3DS"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.changed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.changed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Changed the thumb-sticks to now use a more 3DS-esque circle boundary improving support")
                    )),
                CellConfiguration(image: WhatsNewStatus.fixed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Nintendo 3DS"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.fixed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.fixed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Fixed a crash caused by JIT defaulting to enabled after temporarily removing settings")
                    ))
            ],
            "Settings" : [
                CellConfiguration(image: WhatsNewStatus.changed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "PlayStation 1"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.changed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.changed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added a plethora of new settings including logging levels, PGXP configuration and upscaling")
                    ))
            ],
            "Systems" : [
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Nintendo Wii-U"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added Nintendo Wii-U emulation via Cemu with improvements to the shader compilation and interpreted CPU")
                    )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "Nintendo Switch"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added Switch support with a fully cached interpreter enabling JIT-less emulation")
                    )),
                CellConfiguration(image: WhatsNewStatus.changed.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "PlayStation 1"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.changed.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.changed.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added a fully cached interpreter, PGXP enhancements and a new Metal renderer")
                    )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "PlayStation 3"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added PlayStation 3 emulation via RPCS3 with a fully cached interpreter")
                    )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "PlayStation Portable"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added PSP support")
                    )),
                CellConfiguration(image: WhatsNewStatus.added.image, labels: (
                        LabelConfiguration(alignment: .left,
                                           color: .label,
                                           font: UIFont.regular(from: .headline),
                                           text: "PlayStation Vita"),
                        LabelConfiguration(alignment: .left,
                                           color: WhatsNewStatus.added.color,
                                           font: UIFont.regular(from: .subheadline),
                                           text: WhatsNewStatus.added.rawValue),
                        LabelConfiguration(alignment: .left,
                                           color: .secondaryLabel,
                                           font: UIFont.regular(from: .subheadline),
                                           text: "Added Vita support with a fully cached interpreter and significantly improved thumb-stick support")
                    ))
             */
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

