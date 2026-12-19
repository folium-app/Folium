//
//  GrapeSettings.swift
//  Folium
//
//  Created by Jarrod Norwell on 11/6/2026.
//

import Foundation
import SettingsKit
import UIKit

import Grape

enum GrapeSettingsItems : String, CaseIterable {
    // Core (General)
    case consoleModel = "grape.consoleModel"
    case externalBIOS = "grape.externalBIOS"
    
    // Filesystem (General)
    case dsiNAND = "grape.dsiNAND"
    
    // System (General)
    case dsBatteryLevelOkay = "grape.batteryLevelOkay"
    
    // System (DSi)
    case dsiBatteryLevel = "grape.batteryLevel"
    case dsiBatteryCharging = "grape.batteryCharging"
    
    // System (Startup)
    case skipBootScreen = "grape.skipBootScreen"
    
    var description: String? {
        switch self {
        case .consoleModel:
            "Sets the hardware model the Nintendo DS system will use when emulated"
        case .externalBIOS:
            nil
        case .dsiNAND:
            nil
        case .dsBatteryLevelOkay:
            nil
        case .dsiBatteryLevel:
            nil
        case .dsiBatteryCharging:
            nil
        case .skipBootScreen:
            nil
        }
    }
    
    var title: String {
        switch self {
        case .consoleModel:
            "Console Model"
        case .externalBIOS:
            "External BIOS"
        case .dsiNAND:
            "Select DSi NAND"
        case .dsBatteryLevelOkay:
            "DS Battery"
        case .dsiBatteryLevel:
            "DSi Battery Level"
        case .dsiBatteryCharging:
            "DSi Battery Charging"
        case .skipBootScreen:
            "Skip Boot Screen"
        }
    }
    
    var secondaryTitle: String? {
        switch self {
        case .consoleModel:
            nil
        case .externalBIOS:
            nil
        case .dsiNAND:
            "Required for DSi console mode"
        case .dsBatteryLevelOkay:
            nil
        case .dsiBatteryLevel:
            nil
        case .dsiBatteryCharging:
            nil
        case .skipBootScreen:
            nil
        }
    }
    
    var setting: grape.SETTING {
        switch self {
        case .consoleModel:
                .MODEL
        case .externalBIOS:
                .EXTERNAL_BIOS
        case .dsiNAND:
                .DSI_NAND
        case .dsBatteryLevelOkay:
                .DS_BATTERY
        case .dsiBatteryLevel:
                .DSI_BATTERY_LEVEL
        case .dsiBatteryCharging:
                .DSI_BATTERY_CHARGING
        case .skipBootScreen:
                .SKIP_BOOT_SCREEN
        }
    }
    
    func configuredSetting(controller: UIViewController, delegate: any SettingsDelegate? = nil) -> SettingsItem {
        switch self {
        case .consoleModel:
                .selection(SelectionSetting(values: [
                    SelectionSetting.Selection(index: 0, title: "DS"),
                    SelectionSetting.Selection(index: 1, title: "DSi")
                ],
                                            value: UserDefaults.standard.integer(forKey: rawValue),
                                            key: rawValue,
                                            title: title,
                                            description: description,
                                            secondaryTitle: secondaryTitle,
                                            delegate: delegate))
        case .externalBIOS:
                .boolean(BooleanSetting(value: UserDefaults.standard.bool(forKey: rawValue),
                                        key: rawValue,
                                        title: title,
                                        description: description,
                                        secondaryTitle: secondaryTitle,
                                        delegate: delegate))
        case .dsiNAND:
                .filePicker(FilePickerSetting(controller: controller,
                                              enabled: UserDefaults.standard.integer(forKey: GrapeSettingsItems.consoleModel.rawValue) == 1,
                                              key: rawValue,
                                              title: title,
                                              value: UserDefaults.standard.string(forKey: rawValue)))
        case .dsBatteryLevelOkay:
                .boolean(BooleanSetting(value: UserDefaults.standard.bool(forKey: rawValue),
                                        key: rawValue,
                                        title: title,
                                        description: description,
                                        secondaryTitle: secondaryTitle,
                                        delegate: delegate))
        case .dsiBatteryLevel:
                .integer(InputIntegerSetting(min: 0,
                                             max: 100,
                                             value: UserDefaults.standard.integer(forKey: rawValue),
                                             key: rawValue,
                                             title: title,
                                             description: description,
                                             secondaryTitle: secondaryTitle,
                                             delegate: delegate))
        case .dsiBatteryCharging:
                .boolean(BooleanSetting(value: UserDefaults.standard.bool(forKey: rawValue),
                                        key: rawValue,
                                        title: title,
                                        description: description,
                                        secondaryTitle: secondaryTitle,
                                        delegate: delegate))
        case .skipBootScreen:
                .boolean(BooleanSetting(value: UserDefaults.standard.bool(forKey: rawValue),
                                        key: rawValue,
                                        title: title,
                                        description: description,
                                        secondaryTitle: secondaryTitle,
                                        delegate: delegate))
        }
    }
    
    static func settings(for section: SettingSection) -> [GrapeSettingsItems] {
        switch section {
        case .coreGeneral:
            [
                .consoleModel,
                .externalBIOS
            ]
        case .filesystemGeneral:
            [
                .dsiNAND
            ]
        case .systemGeneral:
            [
                .dsBatteryLevelOkay
            ]
        case .grapeSystemDSi:
            [
                .dsiBatteryCharging,
                .dsiBatteryLevel
            ]
        case .grapeSystemStartup:
            [
                .skipBootScreen
            ]
        default:
            []
        }
    }
}
