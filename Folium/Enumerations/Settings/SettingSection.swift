//
//  SettingSection.swift
//  Folium
//
//  Created by Jarrod Norwell on 7/6/2026.
//

import Foundation
import SettingsKit

enum SettingSection : String, Hashable, Sendable {
    case applicationGeneral,
         coreGeneral,
         debuggingGeneral,
         filesystemGeneral,
         graphicsGeneral,
         soundGeneral,
         systemGeneral
    
    case emulationController
    
    case graphicsResolution
    
    case durianGraphicsBackgroundLayers,
         durianGraphicsLCD,
         durianSoundVolume
    
    case grapeSystemDSi,
         grapeSystemStartup
    
    case mandarineGraphicsPGXP
    
    case premiumExtraFeatures
    
    var title: String {
        switch self {
        case .applicationGeneral:
            "Application"
            
        case .coreGeneral,
                .debuggingGeneral:
            "Core"
            
        case .emulationController:
            "Emulation"
            
        case .filesystemGeneral:
            "Filesystem"
            
        case .graphicsGeneral,
                .graphicsResolution,
                .durianGraphicsBackgroundLayers,
                .durianGraphicsLCD,
                .mandarineGraphicsPGXP:
            "Graphics"
            
        case .soundGeneral,
                .durianSoundVolume:
            "Sound"
            
        case .systemGeneral,
                .grapeSystemDSi,
                .grapeSystemStartup:
            "System"
            
        case .premiumExtraFeatures:
            "Premium"
        }
    }
    
    var secondaryTitle: String {
        switch self {
        case .applicationGeneral,
                .coreGeneral,
                .debuggingGeneral,
                .filesystemGeneral,
                .graphicsGeneral,
                .soundGeneral,
                .systemGeneral:
            "General"
            
        case .emulationController:
            "Controller"
            
        case .graphicsResolution:
            "Resolution"
            
        case .durianGraphicsBackgroundLayers:
            "Background Layers"
            
        case .durianGraphicsLCD:
            "LCD"
            
        case .durianSoundVolume:
            "Volume"
            
        case .grapeSystemDSi:
            "DSi"
            
        case .grapeSystemStartup:
            "Startup"
            
        case .mandarineGraphicsPGXP:
            "PGXP"
            
        case .premiumExtraFeatures:
            "Extra Features"
        }
    }
    
    var visible: Bool {
        switch self {
        case .durianSoundVolume,
                .durianGraphicsBackgroundLayers,
                .durianGraphicsLCD,
                .grapeSystemDSi,
                .grapeSystemStartup,
                .mandarineGraphicsPGXP:
            false
        default:
            true
        }
    }
}
