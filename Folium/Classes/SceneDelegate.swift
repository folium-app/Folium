//
//  SceneDelegate.swift
//  Folium
//
//  Created by Jarrod Norwell on 3/6/2026.
//

import AVFoundation
import ColourKit
import ExtensionsKit
import FontKit
import OnboardingKit
import StoreKit
import SwiftUI
import UIKit

import Cherry
import Cytrus
import Durian
import Grape
import Guava
import Kiwi
import Lychee
import Mandarine
import Mango
import Plum
import Tomato

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    private let userDefaults = UserDefaults.standard
    
    var window: UIWindow? = nil
    
    private var authorizationActors = AuthorizationActors()
    private var directoryManager = DirectoryManager()
    
    private let cherrySystem = CherrySystem()
    private let cytrusSystem = CytrusSystem()
    private let durianSystem = DurianSystem()
    private let grapeSystem = GrapeSystem()
    private let guavaSystem = GuavaSystem()
    private let kiwiSystem = KiwiSystem()
    private let lycheeSystem = LycheeSystem()
    private let mandarineSystem = MandarineSystem()
    private let mangoSystem = MangoSystem()
    private let plumSystem = PlumSystem()
    private let tomatoSystem = TomatoSystem()

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        Task.detached(priority: .background) {
            for await result in Transaction.updates {
                guard case .verified(let transaction) = result else {
                    continue
                }
                
                var inDate: Bool = false
                if let expirationDate = transaction.expirationDate {
                    inDate = expirationDate > Date()
                }
                
                UserDefaults.standard.set(transaction.revocationDate.isNil && inDate, forKey: "extraFeaturesPurchased")
                NotificationCenter.default.post(name: NSNotification.Name("extraFeaturesStatusDidChange"), object: true)
                
                await transaction.finish()
            }
        }
        
        print(URL.documentsDirectory.path)
        
        guard let windowScene = scene as? UIWindowScene else {
            return
        }
        
        let gamePopulationManager = GamePopulationManager(cherrySystem, cytrusSystem, durianSystem, grapeSystem,
                                                          guavaSystem, kiwiSystem, lycheeSystem, mandarineSystem,
                                                          mangoSystem, plumSystem, tomatoSystem)
        let onboardingFlow = OnboardingFlow(authorizationActors, directoryManager, gamePopulationManager)
        
        window = UIWindow(windowScene: windowScene)
        guard let window else {
            return
        }
        
        let onboardingComplete: Bool = UserDefaults.standard.bool(forKey: "folium.onboardingComplete")
        
        window.rootViewController = if onboardingComplete {
            TabController(directoryManager: directoryManager, gamePopulationManager: gamePopulationManager)
        } else {
            FoliumOnboardingController(window.rootViewController ?? UIViewController(), { controller in
                await onboardingFlow.cameraAuthorization(controller)
            })
        }
        
        window.tintColor = .systemIndigo
        window.makeKeyAndVisible()
        
        _ = Task {
            do {
                try await directoryManager.initializeSystemDirectoriesForInitialLaunch()
                
                await cherrySystem.initializePaths()
                await cherrySystem.initializeSystem()
                
                await cytrusSystem.initializeLogging()
                await setSettingsForCytrus()
                
                await durianSystem.initializePaths()
                await durianSystem.initializeSystem()
                await setSettingsForDurian()
                
                await grapeSystem.initializePaths()
                await grapeSystem.initializeSystem()
                await setSettingsForGrape()
                
                await guavaSystem.initializePaths()
                await guavaSystem.initializeSystem()
                
                await kiwiSystem.initializePaths()
                await kiwiSystem.initializeSystem()
                await setSettingsForKiwi()
                
                await lycheeSystem.initializePaths()
                await lycheeSystem.initializeSystem()
                
                await mandarineSystem.initializePaths()
                await mandarineSystem.initializeMemoryCards()
                await mandarineSystem.initializeSystem()
                
                await mangoSystem.initializePaths()
                await mangoSystem.initializeSystem()
                
                await plumSystem.initializePaths()
                await plumSystem.initializeSystem()
                
                await tomatoSystem.initializePaths()
                await tomatoSystem.initializeSystem()
                await setSettingsForTomato()
                
                try await directoryManager.scanSystemDirectoriesForInitialLaunch()
                
                let session: AVAudioSession = AVAudioSession.sharedInstance()
                DispatchQueue.global(qos: .background).async {
                    do {
                        try session.setCategory(.playback, options: [.mixWithOthers])
                        try session.setActive(true)
                    } catch {
                        print(error, error.localizedDescription)
                    }
                }
            } catch {
                print(error.localizedDescription)
            }
        }
        
        initializeUserDefaultsWithDefaultValues()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        NotificationCenter.default.post(name: .applicationStateDidChange, object: ApplicationState.disconnected)
    }

    func sceneDidBecomeActive(_ scene: UIScene) {}

    func sceneWillResignActive(_ scene: UIScene) {}

    func sceneWillEnterForeground(_ scene: UIScene) {
        NotificationCenter.default.post(name: .applicationStateDidChange, object: ApplicationState.foregrounded)
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        NotificationCenter.default.post(name: .applicationStateDidChange, object: ApplicationState.backgrounded)
    }
    
    private func initializeUserDefaultsWithDefaultValues() {
        if !userDefaults.bool(forKey: "folium.2.4.4.resetAllSettings"), let bundleIdentifier = Bundle.main.bundleIdentifier {
            userDefaults.removePersistentDomain(forName: bundleIdentifier)
            userDefaults.set(true, forKey: "folium.2.4.4.resetAllSettings")
        }
        
        let systemsWithDefaultValues: [System : [String : Any]] = [
            .durian : [
                "consoleModel" : 0,
                "useBootrom" : false,
                
                "blendFrames" : false,
                "disableSprites" : false,
                
                "hideBackgroundLayerScreen1" : false,
                "hideBackgroundLayerScreen2" : false,
                
                "lcdAdjustColors" : false,
                "lcdShowIcons" : false,
                
                "audioMode" : 0,
                
                "channel1Volume" : 100,
                "channel2Volume" : 100,
                "channel3Volume" : 100,
                "channel4Volume" : 100,
                "channel5Volume" : 100
            ],
            .grape : [
                "consoleModel" : 0,
                "externalBIOS" : true,
                
                "dsiNAND" : "",
                
                "batteryLevelOkay" : true,
                
                "batteryLevel" : 100,
                "batteryCharging" : false,
                
                "skipBootScreen" : true
            ]
            
            /*
            .cytrus : [
                "asyncFilesystemOperations" : true,
                "asyncPresentation" : true,
                "asyncShaderCompilation" : false,
                "cpuClockPercent" : 100,
                "cpuJIT" : false,
                "deterministicAsyncOperations" : false,
                "fastInterpreter" : true,
                "new3DSMode" : true,
                "requiredOnlineLLEModules" : false,
                
                "logFilter" : "Info",
                
                "graphicsAPI" : 2,
                "hardwareShader" : true,
                "integerScaling" : false,
                "rightEyeRender" : true,
                "skipDuplicateFrames" : false,
                "vsync" : false,
                
                "resolutionScaleFactor" : 1,
                
                "shaderJIT" : false,
                "shadersAccurateMultiply" : true,
                "spirvOptimizer" : false,
                "spirvShaderGeneration" : true,
                
                "simulate3DSGPUTimings" : false,
                
                "textureFilter" : 0,
                "textureSampling" : 0,
                
                "audioEmulationMode" : 0,
                "audioStretching" : true,
                "inputType" : 6,
                "outputType" : 7,
                "realtimeAudio" : false,
                "simulateHeadphonesPluggedIn" : false,
                
                "regionFreePatch" : true,
                "regionValue" : -1,
                
                "stepsPerHour" : 0,
                
                "webAPIURL" : "http://88.198.47.46:5000"
            ],
            .durian : [
                "consoleModel" : 0,
                "adjustColours" : false,
                "blendFrames" : false,
                "showIcons" : false
            ],
            .grape : [
                "skipBootScreen" : true,
                "consoleModel" : 0
            ],
            .kiwi : [
                "adjustColours" : true,
                "blendFrames" : true
            ],
            .mandarine : [
                "logBios" : false,
                "logCdrom" : false,
                "logController" : false,
                "logDma" : false,
                "logGpu" : false,
                "logGte" : false,
                "logMdec" : false,
                "logMemoryCard" : false,
                "logMemoryControl" : false,
                "logSpu" : false,
                "logSystem" : true,
                
                "forceNTSC" : false,
                "forceWidescreen" : false,
                "nativeTextureFormat" : true,
                "vsync" : false,
                "widescreen" : false,
                
                "height" : 480,
                "width" : 640,
                
                "soundEnabled" : true,
                
                "extendedMemory" : false,
                "preserveState" : true,
                "timeTravel" : false
            ],
            .tomato : [
                "skipBootScreen" : false,
                
                "adjustColours" : true,
                "blendFrames" : true,
                "frameSkipping" : false
            ]
             */
        ]
        
        let applicationDefaultValues : [String : Any] = [
            "defaultSystemForLibrary" : 2
        ]
        
        for (system, defaultValues) in systemsWithDefaultValues {
            for (key, value) in defaultValues {
                if userDefaults.value(forKey: "\(system.string.localizedLowercase).\(key)") == nil {
                    userDefaults.set(value, forKey: "\(system.string.localizedLowercase).\(key)")
                }
            }
        }
        
        for (key, value) in applicationDefaultValues {
            if userDefaults.value(forKey: "folium.\(key)") == nil {
                userDefaults.set(value, forKey: "folium.\(key)")
            }
        }
    }
    
    func setSettingsForCytrus() async {
        /*
        await SettingsHeaders.cytrusHeaders.asyncForEach { header in
            await CytrusSettingsItems.settings(header).asyncForEach { item in
                guard let settingForCytrus: (setting: cytrus.SETTING, type: Any.Type) = CytrusSettingsItems.settings[item] else {
                    return
                }
                
                Task {
                    switch settingForCytrus.type {
                    case is Bool.Type:
                        _ = await cytrusSystem.setSetting(setting: settingForCytrus.setting, value: UserDefaults.standard.bool(forKey: item.rawValue))
                    case is Int.Type:
                        _ = await cytrusSystem.setSetting(setting: settingForCytrus.setting, value: UserDefaults.standard.integer(forKey: item.rawValue))
                    default:
                        break
                    }
                }
            }
        }
         */
    }
    
    func setSettingsForDurian() async {
        for setting in DurianSettingsItems.allCases {
            switch setting {
            case .consoleModel:
                await durianSystem.setSetting(setting: .MODEL, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .useBootrom:
                await durianSystem.setSetting(setting: .USE_BOOTROM, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .blendFrames:
                await durianSystem.setSetting(setting: .BLEND_FRAMES, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .lcdAdjustColors:
                await durianSystem.setSetting(setting: .LCD_ADJUST_COLORS, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .lcdShowIcons:
                await durianSystem.setSetting(setting: .LCD_SHOW_ICONS, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .hideBackgroundLayerScreen1:
                await durianSystem.setSetting(setting: .HIDE_BACKGROUND_LAYERS, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .hideBackgroundLayerScreen2:
                await durianSystem.setSetting(setting: .HIDE_BACKGROUND_LAYERS, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 1)
            case .disableSprites:
                await durianSystem.setSetting(setting: .DISABLE_SPRITES, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .audioMode:
                await durianSystem.setSetting(setting: .AUDIO_MODE, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .channel1Volume:
                await durianSystem.setSetting(setting: .CHANNEL_VOLUME, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .channel2Volume:
                await durianSystem.setSetting(setting: .CHANNEL_VOLUME, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 1)
            case .channel3Volume:
                await durianSystem.setSetting(setting: .CHANNEL_VOLUME, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 2)
            case .channel4Volume:
                await durianSystem.setSetting(setting: .CHANNEL_VOLUME, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 3)
            case .channel5Volume:
                await durianSystem.setSetting(setting: .CHANNEL_VOLUME, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 4)
            }
        }
    }
    
    func setSettingsForGrape() async {
        for setting in GrapeSettingsItems.allCases {
            switch setting {
            case .consoleModel:
                await grapeSystem.setSetting(setting: .MODEL, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .externalBIOS:
                await grapeSystem.setSetting(setting: .EXTERNAL_BIOS, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .dsiNAND:
                break // TODO
            case .dsBatteryLevelOkay:
                await grapeSystem.setSetting(setting: .DS_BATTERY, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .dsiBatteryLevel:
                await grapeSystem.setSetting(setting: .DSI_BATTERY_LEVEL, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .dsiBatteryCharging:
                await grapeSystem.setSetting(setting: .DSI_BATTERY_CHARGING, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .skipBootScreen:
                await grapeSystem.setSetting(setting: .SKIP_BOOT_SCREEN, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            }
        }
    }
    
    func setSettingsForKiwi() async {
        /*
        let settingsForKiwi: [KiwiSettingsItems : kiwi.SETTING] = [
            .adjustColours : kiwi.SETTING.ADJUST_COLOURS,
            .blendFrames : kiwi.SETTING.BLEND_FRAMES
        ]
        
        await SettingsHeaders.kiwiHeaders.asyncForEach { header in
            await KiwiSettingsItems.settings(header).asyncForEach { item in
                guard let settingForKiwi: kiwi.SETTING = settingsForKiwi[item] else {
                    return
                }
                
                _ = await kiwiSystem.setSetting(setting: settingForKiwi, value: UserDefaults.standard.value(forKey: item.rawValue))
            }
        }
         */
    }
    
    func setSettingsForMandarine() {
        /*
        let settingsForMandarine: [MandarineSettingsItems : mandarine.SETTING] = [
            .extendedMemory : mandarine.SETTING.EXTENDED_MEMORY,
            .forceNTSC : mandarine.SETTING.FORCE_NTSC,
            .forceWidescreen : mandarine.SETTING.FORCE_WIDESCREEN,
            .logBios : mandarine.SETTING.LOG_BIOS,
            .logCdrom : mandarine.SETTING.LOG_CDROM,
            .logController : mandarine.SETTING.LOG_CONTROLLER,
            .logDma : mandarine.SETTING.LOG_DMA,
            .logGpu : mandarine.SETTING.LOG_GPU,
            .logGte : mandarine.SETTING.LOG_GTE,
            .logMdec : mandarine.SETTING.LOG_MDEC,
            .logMemoryCard : mandarine.SETTING.LOG_MEMORY_CARD,
            .logMemoryControl : mandarine.SETTING.LOG_MEMORY_CONTROL,
            .logSpu : mandarine.SETTING.LOG_SPU,
            .logSystem : mandarine.SETTING.LOG_SYSTEM,
            .nativeTextureFormat : mandarine.SETTING.NATIVE_TEXTURE_FORMAT,
            .preserveState : mandarine.SETTING.PRESERVE_STATE,
            .soundEnabled : mandarine.SETTING.SOUND_ENABLED,
            .timeTravel : mandarine.SETTING.TIME_TRAVEL,
            .vsync : mandarine.SETTING.VSYNC,
            .widescreen : mandarine.SETTING.WIDESCREEN
        ]
        
        SettingsHeaders.mandarineHeaders.forEach { header in
            MandarineSettingsItems.settings(header).forEach { item in
                guard let settingForMandarine: mandarine.SETTING = settingsForMandarine[item] else {
                    return
                }
                
                Task {
                    await mandarineSystem.setSetting(setting: settingForMandarine, value: UserDefaults.standard.value(forKey: item.rawValue))
                }
            }
        }
         */
    }
    
    func setSettingsForTomato() async {
        /*
        let settingsForTomato: [TomatoSettingsItems : tomato.SETTING] = [
            .skipBootScreen : tomato.SETTING.SKIP_BOOT_SCREEN,
            
            .adjustColours : tomato.SETTING.ADJUST_COLOURS,
            .blendFrames : tomato.SETTING.BLEND_FRAMES,
            .frameSkipping : tomato.SETTING.FRAME_SKIPPING
        ]
        
        await SettingsHeaders.tomatoHeaders.asyncForEach { header in
            await TomatoSettingsItems.settings(header).asyncForEach { item in
                guard let settingForTomato: tomato.SETTING = settingsForTomato[item] else {
                    return
                }
                
                _ = await tomatoSystem.setSetting(setting: settingForTomato, value: UserDefaults.standard.value(forKey: item.rawValue))
            }
        }
         */
    }
}
