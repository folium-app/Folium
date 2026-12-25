//
//  MandarineSettingsItems.swift
//  Folium
//
//  Created by Jarrod Norwell on 7/6/2026.
//

import Foundation
import SettingsKit
import UIKit

import Mandarine

enum MandarineSettingsItems : String, CaseIterable {
    // Debugging (General)
    case logBios = "mandarine.logBios"
    case logCdrom = "mandarine.logCdrom"
    case logController = "mandarine.logController"
    case logDma = "mandarine.logDma"
    case logGpu = "mandarine.logGpu"
    case logGte = "mandarine.logGte"
    case logMdec = "mandarine.logMdec"
    case logMemoryCard = "mandarine.logMemoryCard"
    case logMemoryControl = "mandarine.logMemoryControl"
    case logSpu = "mandarine.logSpu"
    case logSystem = "mandarine.logSystem"
    
    // Graphics (General)
    case forceNTSC = "mandarine.forceNTSC"
    case forceWidescreen = "mandarine.forceWidescreen"
    case nativeTextureFormat = "mandarine.nativeTextureFormat"
    case vsync = "mandarine.vsync"
    case widescreen = "mandarine.widescreen"
    
    // Graphics (PGXP)
    case pgxpEnabled = "mandarine.pgxpEnabled"
    case pgxpTextureCorrection = "mandarine.pgxpTextureCorrection"
    case pgxpColorCorrection = "mandarine.pgxpColorCorrection"
    case pgxpCullingCorrection = "mandarine.pgxpCullingCorrection"
    case pgxpPreserveProjection = "mandarine.pgxpPreserveProjection"
    case pgxpCpuMode = "mandarine.pgxpCpuMode"
    case pgxpVertexCache = "mandarine.pgxpVertexCache"
    
    // Graphics (Resolution)
    case multiplier = "mandarine.multiplier"
    
    // Sound (General)
    case soundEnabled = "mandarine.soundEnabled"
    
    // System (General)
    case cachedInterpreter = "mandarine.cachedInterpreter"
    case extendedMemory = "mandarine.extendedMemory"
    case preserveState = "mandarine.preserveState"
    case timeTravel = "mandarine.timeTravel"
    
    var description: String? {
        switch self {
        case .logBios:
            nil
        case .logCdrom:
            nil
        case .logController:
            nil
        case .logDma:
            nil
        case .logGpu:
            nil
        case .logGte:
            nil
        case .logMdec:
            nil
        case .logMemoryCard:
            nil
        case .logMemoryControl:
            nil
        case .logSpu:
            nil
        case .logSystem:
            nil
        case .forceNTSC:
            nil
        case .forceWidescreen:
            nil
        case .nativeTextureFormat:
            nil
        case .vsync:
            nil
        case .widescreen:
            nil
        case .multiplier:
            nil
        case .soundEnabled:
            nil
        case .cachedInterpreter:
            nil
        case .extendedMemory:
            nil
        case .preserveState:
            nil
        case .timeTravel:
            nil
        case .pgxpEnabled:
            nil
        case .pgxpTextureCorrection:
            nil
        case .pgxpColorCorrection:
            nil
        case .pgxpCullingCorrection:
            nil
        case .pgxpPreserveProjection:
            nil
        case .pgxpCpuMode:
            nil
        case .pgxpVertexCache:
            nil
        }
    }
    
    var title: String {
        switch self {
        case .logBios:
            "Log BIOS"
        case .logCdrom:
            "Log CD-ROM"
        case .logController:
            "Log Controller"
        case .logDma:
            "Log DMA"
        case .logGpu:
            "Log DMA"
        case .logGte:
            "Log GTE"
        case .logMdec:
            "Log MDEC"
        case .logMemoryCard:
            "Log Memory Card"
        case .logMemoryControl:
            "Log Memory Control"
        case .logSpu:
            "Log SPU"
        case .logSystem:
            "Log System"
        case .forceNTSC:
            "Force NTSC"
        case .forceWidescreen:
            "Force Widescreen"
        case .nativeTextureFormat:
            "Native Texture Format"
        case .vsync:
            "V-Sync"
        case .widescreen:
            "Widescreen"
        case .multiplier:
            "Multiplier"
        case .soundEnabled:
            "Sound"
        case .cachedInterpreter:
            "Cached Interpreter"
        case .extendedMemory:
            "Extended Memory"
        case .preserveState:
            "Preserve State"
        case .timeTravel:
            "Time Travel"
        case .pgxpEnabled:
            "Enabled"
        case .pgxpTextureCorrection:
            "Texture Correction"
        case .pgxpColorCorrection:
            "Color Correction"
        case .pgxpCullingCorrection:
            "Culling Correction"
        case .pgxpPreserveProjection:
            "Preserve Projection"
        case .pgxpCpuMode:
            "CPU Mode"
        case .pgxpVertexCache:
            "Vertex Cache"
        }
    }
    
    var secondaryTitle: String? {
        switch self {
        case .logBios:
            nil
        case .logCdrom:
            nil
        case .logController:
            nil
        case .logDma:
            nil
        case .logGpu:
            nil
        case .logGte:
            nil
        case .logMdec:
            nil
        case .logMemoryCard:
            nil
        case .logMemoryControl:
            nil
        case .logSpu:
            nil
        case .logSystem:
            nil
        case .forceNTSC:
            nil
        case .forceWidescreen:
            nil
        case .nativeTextureFormat:
            nil
        case .vsync:
            nil
        case .widescreen:
            nil
        case .multiplier:
            nil
        case .soundEnabled:
            nil
        case .cachedInterpreter:
            nil
        case .extendedMemory:
            "Extend to 8 MB"
        case .preserveState:
            nil
        case .timeTravel:
            nil
        case .pgxpEnabled:
            nil
        case .pgxpTextureCorrection:
            nil
        case .pgxpColorCorrection:
            nil
        case .pgxpCullingCorrection:
            nil
        case .pgxpPreserveProjection:
            nil
        case .pgxpCpuMode:
            nil
        case .pgxpVertexCache:
            nil
        }
    }
    
    var setting: mandarine.SETTING {
        switch self {
        case .logBios:
                .LOG_BIOS
        case .logCdrom:
                .LOG_CDROM
        case .logController:
                .LOG_CONTROLLER
        case .logDma:
                .LOG_DMA
        case .logGpu:
                .LOG_GPU
        case .logGte:
                .LOG_GTE
        case .logMdec:
                .LOG_MDEC
        case .logMemoryCard:
                .LOG_MEMORY_CARD
        case .logMemoryControl:
                .LOG_MEMORY_CONTROL
        case .logSpu:
                .LOG_SPU
        case .logSystem:
                .LOG_SYSTEM
        case .forceNTSC:
                .FORCE_NTSC
        case .forceWidescreen:
                .FORCE_WIDESCREEN
        case .nativeTextureFormat:
                .NATIVE_TEXTURE_FORMAT
        case .vsync:
                .VSYNC
        case .widescreen:
                .WIDESCREEN
        case .multiplier:
                .RESOLUTION
        case .soundEnabled:
                .SOUND_ENABLED
        case .cachedInterpreter:
                .CACHED_INTERPRETER
        case .extendedMemory:
                .EXTENDED_MEMORY
        case .preserveState:
                .PRESERVE_STATE
        case .timeTravel:
                .TIME_TRAVEL
        case .pgxpEnabled:
                .PGXP_ENABLED
        case .pgxpTextureCorrection:
                .PGXP_TEXTURE_CORRECTION
        case .pgxpColorCorrection:
                .PGXP_COLOR_CORRECTION
        case .pgxpCullingCorrection:
                .PGXP_CULLING_CORRECTION
        case .pgxpPreserveProjection:
                .PGXP_PRESERVE_PROJECTiON
        case .pgxpCpuMode:
                .PGXP_CPU_MODE
        case .pgxpVertexCache:
                .PGXP_VERTEX_CACHE
        }
    }
    
    func configuredSetting(controller: UIViewController, delegate: any SettingsDelegate? = nil) -> SettingsItem {
        switch self {
        case .logBios,
                .logCdrom,
                .logController,
                .logDma,
                .logGpu,
                .logGte,
                .logMdec,
                .logMemoryCard,
                .logMemoryControl,
                .logSpu,
                .logSystem:
                .selection(SelectionSetting(values: [
                    SelectionSetting.Selection(index: 0, title: "Off"),
                    SelectionSetting.Selection(index: 1, title: "Low"),
                    SelectionSetting.Selection(index: 2, title: "Medium"),
                    SelectionSetting.Selection(index: 3, title: "High"),
                ],
                                            value: UserDefaults.standard.integer(forKey: rawValue),
                                            key: rawValue,
                                            title: title,
                                            description: description,
                                            secondaryTitle: secondaryTitle,
                                            delegate: delegate))
            case .forceNTSC,
                .forceWidescreen,
                .nativeTextureFormat,
                .vsync,
                .widescreen,
                .soundEnabled,
                .cachedInterpreter,
                .extendedMemory,
                .preserveState,
                .timeTravel,
                .pgxpEnabled,
                .pgxpTextureCorrection,
                .pgxpColorCorrection,
                .pgxpCullingCorrection,
                .pgxpPreserveProjection,
                .pgxpCpuMode,
                .pgxpVertexCache:
                .boolean(BooleanSetting(value: UserDefaults.standard.bool(forKey: rawValue),
                                        key: rawValue,
                                        title: title,
                                        description: description,
                                        secondaryTitle: secondaryTitle,
                                        delegate: delegate))
        
        case .multiplier:
                .selection(SelectionSetting(values: [
                    SelectionSetting.Selection(index: 0, title: "Native"),
                    SelectionSetting.Selection(index: 1, title: "2x"),
                    SelectionSetting.Selection(index: 2, title: "3x"),
                    SelectionSetting.Selection(index: 3, title: "4x"),
                    SelectionSetting.Selection(index: 4, title: "5x"),
                    SelectionSetting.Selection(index: 5, title: "6x"),
                    SelectionSetting.Selection(index: 6, title: "7x"),
                    SelectionSetting.Selection(index: 7, title: "8x")
                ],
                                            value: UserDefaults.standard.integer(forKey: rawValue),
                                            key: rawValue,
                                            title: title,
                                            description: description,
                                            secondaryTitle: secondaryTitle,
                                            delegate: delegate))
        }
    }
    
    static func settings(for section: SettingSection) -> [MandarineSettingsItems] {
        switch section {
        case .debuggingGeneral:
            [
                .logBios,
                .logCdrom,
                .logController,
                .logDma,
                .logGpu,
                .logGte,
                .logMdec,
                .logMemoryCard,
                .logMemoryControl,
                .logSpu,
                .logSystem
            ]
        case .graphicsGeneral:
            [
                .forceNTSC,
                .forceWidescreen,
                .nativeTextureFormat,
                .vsync,
                .widescreen
            ]
        case .mandarineGraphicsPGXP:
            [
                .pgxpEnabled,
                .pgxpTextureCorrection,
                .pgxpColorCorrection,
                .pgxpCullingCorrection,
                .pgxpPreserveProjection,
                .pgxpCpuMode,
                .pgxpVertexCache
            ]
        case .graphicsResolution:
            [
                .multiplier
            ]
        case .soundGeneral:
            [
                .soundEnabled
            ]
        case .systemGeneral:
            [
                .cachedInterpreter,
                .extendedMemory,
                .preserveState,
                .timeTravel
            ]
        default:
            []
        }
    }
}
