//
//  PreInstallPackageController.swift
//  Folium
//
//  Created by Jarrod Norwell on 25/12/2026.
//

import ColourKit
import ExtensionsKit
import FontKit
import OnboardingKit
import SwiftUI

final class PreInstallPackageController : OBController {
    init(_ viewController: UIViewController, _ handler: @escaping @MainActor (UIViewController) async -> Void) {
        let textFont: UIFont = .regular(from: .compatibleExtraLargeTitle)
        
        let image: UIImage? = UIImage(systemName: "shippingbox.and.arrow.backward")
        
        let textConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                       color: .label,
                                                                       font: textFont,
                                                                       text: "Pre-Install Package")
        
        let secondaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                color: .secondaryLabel,
                                                                                font: UIFont.regular(from: .body),
                                                                                text: "Required for PlayStation Vita games to function, installed via tapping an installed Vita game")
        
        let buttons: [(UIButton.Configuration, @MainActor (UIViewController) async -> Void)] = [
            (UIButton.Configuration.configuration(.large, .capsule, UIImage(systemName: "arrow.down"), nil), { controller in
                if let url = URL(string: "https://github.com/vion-app-org/RequiredFiles/releases/download/1.0/PREINSTALL.PUP") {
                    await UIApplication.shared.open(url)
                }
            }),
            (UIButton.Configuration.configuration(.large, .capsule, nil, "Continue"), { controller in
                await handler(controller)
            })
        ]
        
        let configuration: OBControllerConfiguration = OBControllerConfiguration(image: image,
                                                                                 textConfiguration: textConfiguration,
                                                                                 secondaryConfiguration: secondaryTextConfiguration,
                                                                                 tertiaryConfiguration: nil,
                                                                                 buttons: buttons,
                                                                                 colors: Color.vibrantGreens)
        
        super.init(configuration: configuration)
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
