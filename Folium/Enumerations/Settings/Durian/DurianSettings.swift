//
//  DurianSettings.swift
//  Folium
//
//  Created by Jarrod Norwell on 8/6/2026.
//

import Foundation
import SettingsKit
import UIKit

import Durian

enum DurianSettingsItems : String, CaseIterable {
    // Core (General)
    case consoleModel = "durian.consoleModel"
    case useBootrom = "durian.useBootrom"
    
    // Graphics (General)
    case blendFrames = "durian.blendFrames"
    case disableSprites = "durian.disableSprites"
    
    case hideBackgroundLayerScreen1 = "durian.hideBackgroundLayerScreen1"
    case hideBackgroundLayerScreen2 = "durian.hideBackgroundLayerScreen2"
    
    case lcdAdjustColors = "durian.lcdAdjustColors"
    case lcdShowIcons = "durian.lcdShowIcons"
    
    // Sound (General)
    case audioMode = "durian.audioMode"
    
    // Sound (Volume)
    case channel1Volume = "durian.channel1Volume"
    case channel2Volume = "durian.channel2Volume"
    case channel3Volume = "durian.channel3Volume"
    case channel4Volume = "durian.channel4Volume"
    case channel5Volume = "durian.channel5Volume"
    
    var description: String? {
        switch self {
        case .consoleModel:
            "Sets the hardware model the WonderSwan system will use when emulated"
        case .useBootrom:
            nil
        case .blendFrames:
            nil
        case .lcdAdjustColors:
            nil
        case .lcdShowIcons:
            nil
        case .hideBackgroundLayerScreen1,
                .hideBackgroundLayerScreen2:
            nil
        case .disableSprites:
            nil
        case .audioMode:
            nil
        case .channel1Volume:
            nil
        case .channel2Volume:
            nil
        case .channel3Volume:
            nil
        case .channel4Volume:
            nil
        case .channel5Volume:
            nil
        }
    }
    
    var title: String {
        switch self {
        case .consoleModel:
            "Console Model"
        case .useBootrom:
            "Use Bootrom"
        case .blendFrames:
            "Blend Frames"
        case .lcdAdjustColors:
            "LCD Adjust Colors"
        case .lcdShowIcons:
            "LCD Show Icons"
        case .hideBackgroundLayerScreen1,
                .hideBackgroundLayerScreen2:
            "Hide Background Layer"
        case .disableSprites:
            "Disable Sprites"
        case .audioMode:
            "Audio Mode"
        case .channel1Volume:
            "Channel 1 Volume"
        case .channel2Volume:
            "Channel 2 Volume"
        case .channel3Volume:
            "Channel 3 Volume"
        case .channel4Volume:
            "Channel 4 Volume"
        case .channel5Volume:
            "Channel 5 Volume"
        }
    }
    
    var secondaryTitle: String? {
        switch self {
        case .consoleModel:
            nil
        case .useBootrom:
            nil
        case .blendFrames:
            nil
        case .lcdAdjustColors:
            nil
        case .lcdShowIcons:
            nil
        case .hideBackgroundLayerScreen1:
            "Screen 1"
        case .hideBackgroundLayerScreen2:
            "Screen 2"
        case .disableSprites:
            nil
        case .audioMode:
            nil
        case .channel1Volume:
            "Wavetable"
        case .channel2Volume:
            "Wavetable / 8-bit PCM"
        case .channel3Volume:
            "Wavetable / Frequency Sweep"
        case .channel4Volume:
            "Wavetable / LFSR Noise"
        case .channel5Volume:
            "Hyper Voice (Color only)"
        }
    }
    
    var setting: durian.SETTING {
        switch self {
        case .consoleModel:
                .MODEL
        case .useBootrom:
                .USE_BOOTROM
        case .blendFrames:
                .BLEND_FRAMES
        case .disableSprites:
                .DISABLE_SPRITES
        case .hideBackgroundLayerScreen1:
                .HIDE_BACKGROUND_LAYERS
        case .hideBackgroundLayerScreen2:
                .HIDE_BACKGROUND_LAYERS
        case .lcdAdjustColors:
                .LCD_ADJUST_COLORS
        case .lcdShowIcons:
                .LCD_SHOW_ICONS
        case .audioMode:
                .AUDIO_MODE
        case .channel1Volume:
                .CHANNEL_VOLUME
        case .channel2Volume:
                .CHANNEL_VOLUME
        case .channel3Volume:
                .CHANNEL_VOLUME
        case .channel4Volume:
                .CHANNEL_VOLUME
        case .channel5Volume:
                .CHANNEL_VOLUME
        }
    }
    
    func configuredSetting(controller: UIViewController, delegate: any SettingsDelegate? = nil) -> SettingsItem {
        switch self {
        case .consoleModel:
                .selection(SelectionSetting(values: [
                    SelectionSetting.Selection(index: 0, title: "Auto"),
                    SelectionSetting.Selection(index: 1, title: "Monochrome"),
                    SelectionSetting.Selection(index: 2, title: "Color"),
                    SelectionSetting.Selection(index: 3, title: "SwanCrystal"),
                    SelectionSetting.Selection(index: 4, title: "Pocket Challenge")
                ],
                                            value: UserDefaults.standard.integer(forKey: rawValue),
                                            key: rawValue,
                                            title: title,
                                            description: description,
                                            secondaryTitle: secondaryTitle,
                                            delegate: delegate))
        case .blendFrames,
                .disableSprites,
                .lcdAdjustColors,
                .lcdShowIcons,
                .useBootrom:
                .boolean(BooleanSetting(value: UserDefaults.standard.bool(forKey: rawValue),
                                        key: rawValue,
                                        title: title,
                                        description: description,
                                        secondaryTitle: secondaryTitle,delegate: delegate))
            
        case .hideBackgroundLayerScreen1,
                .hideBackgroundLayerScreen2:
                .boolean(BooleanSetting(value: UserDefaults.standard.bool(forKey: rawValue),
                                        key: rawValue,
                                        title: title,
                                        description: description,
                                        secondaryTitle: secondaryTitle,delegate: delegate))
        case .audioMode:
                .selection(SelectionSetting(values: [
                    SelectionSetting.Selection(index: 0, title: "Headphones"),
                    SelectionSetting.Selection(index: 1, title: "Speakers")
                ],
                                            value: UserDefaults.standard.integer(forKey: rawValue),
                                            key: rawValue,
                                            title: title,
                                            description: description,
                                            secondaryTitle: secondaryTitle,
                                            delegate: delegate))
            
        case .channel1Volume,
                .channel2Volume,
                .channel3Volume,
                .channel4Volume,
                .channel5Volume:
                .integer(InputIntegerSetting(min: 0,
                                             max: 100,
                                             value: UserDefaults.standard.integer(forKey: rawValue),
                                             key: rawValue,
                                             title: title,
                                             description: description,
                                             secondaryTitle: secondaryTitle,
                                             delegate: delegate))
        }
    }
    
    static func settings(for section: SettingSection) -> [DurianSettingsItems] {
        switch section {
        case .coreGeneral:
            [
                .consoleModel,
                .useBootrom
            ]
        case .graphicsGeneral:
            [
                .blendFrames,
                .disableSprites
            ]
        case .durianGraphicsBackgroundLayers:
            [
                .hideBackgroundLayerScreen1,
                .hideBackgroundLayerScreen2
            ]
        case .durianGraphicsLCD:
            [
                .lcdAdjustColors,
                .lcdShowIcons
            ]
        case .soundGeneral:
            [
                .audioMode
            ]
        case .durianSoundVolume:
            [
                .channel1Volume,
                .channel2Volume,
                .channel3Volume,
                .channel4Volume,
                .channel5Volume
            ]
        default:
            []
        }
    }
}
