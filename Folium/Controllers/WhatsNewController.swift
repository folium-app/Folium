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
                UserDefaults.standard.set(true, forKey: "folium.2.6.2.whatsNewComplete")
                
                let presenting = controller.presentingViewController
                controller.dismiss(animated: true) {
                    if let presenting {
                        let fontPackageController = FontsPackageController(presenting, { controller in
                            let firmwarePackageController = FirmwarePackageController(presenting, { controller in
                                let preinstallPackageController = PreInstallPackageController(presenting, { controller in
                                    controller.dismiss(animated: true)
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
            "Systems" : [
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
                                           text: "Added a fully cached interpreter, PGXP support, Metal support and more")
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
                                           text: "Added Vita3K support with a fully cached interpreter enabling JIT-less emulation and significantly improved thumb-stick support")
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

