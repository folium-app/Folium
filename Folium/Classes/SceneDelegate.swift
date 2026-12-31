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

@preconcurrency import CemuCore
@preconcurrency import LudaraCore
@preconcurrency import PPSSPPKit
@preconcurrency import RPCS3Kit
import VionBridge

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    private let userDefaults = UserDefaults.standard
    
    var window: UIWindow? = nil
    
    private var authorizationActors = AuthorizationActors()
    private var directoryManager = DirectoryManager()
    
    private let apricotSystem = CemuEmulator.shared
    private let bananaSystem = PSPEmulator.shared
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
    private let soursopSystem = RPCS3Emulator.shared
    private let strawberrySystem = LudaraEmulator.shared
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
        
        if !userDefaults.bool(forKey: "folium.2.6.6.resetAllSettings"), let bundleIdentifier = Bundle.main.bundleIdentifier {
            userDefaults.removePersistentDomain(forName: bundleIdentifier)
            userDefaults.set(true, forKey: "folium.2.6.6.resetAllSettings")
        }
        
        _ = Task {
            do {
                try await directoryManager.initializeSystemDirectoriesForInitialLaunch()
                
                transferApricotKeysToKeysFolder()
                transferStrawberryKeysToKeysFolder()
                
                do {
                    try apricotSystem.initializeFolders(at: URL.documentsDirectory.appending(component: "Apricot"))
                    
                    let bananaDirectoryURL = URL.documentsDirectory.appending(component: "Banana")
                    
                    let configuration = PSPConfiguration()
                    configuration.memoryStickURL = bananaDirectoryURL
                    configuration.setURL(bananaDirectoryURL.appending(component: "cache"), for: .cache)
                    configuration.setURL(bananaDirectoryURL.appending(component: "cheats"), for: .cheats)
                    configuration.setURL(bananaDirectoryURL.appending(component: "games"), for: .games)
                    configuration.setURL(bananaDirectoryURL.appending(component: "homebrew"), for: .homebrew)
                    configuration.setURL(bananaDirectoryURL.appending(component: "overlays"), for: .overlays)
                    configuration.setURL(bananaDirectoryURL.appending(component: "plugins"), for: .plugins)
                    configuration.setURL(bananaDirectoryURL.appending(component: "save_states"), for: .saveStates)
                    configuration.setURL(bananaDirectoryURL.appending(component: "saves"), for: .saves)
                    configuration.setURL(bananaDirectoryURL.appending(component: "settings"), for: .settings)
                    configuration.setURL(bananaDirectoryURL.appending(component: "shaders"), for: .shaders)
                    configuration.setURL(bananaDirectoryURL.appending(component: "system_data"), for: .systemFiles)
                    configuration.setURL(bananaDirectoryURL.appending(component: "textures"), for: .textures)
                    
                    try bananaSystem.setUp(with: configuration)
                    
                    try strawberrySystem.initialize(rootURL: URL.documentsDirectory.appending(component: "Strawberry"))
                    strawberrySystem.reloadKeys()
                } catch {
                    print(#file, #function, #line, error, error.localizedDescription)
                }
                
                initialize_folders(std.string(URL.documentsDirectory.appending(component: "Fig").path))
                extractAndCopyResourcesFolder()
                
                await cherrySystem.initializePaths()
                await cherrySystem.initializeSystem()
                
                await cytrusSystem.initializeLogging()
                await cytrusSystem.initializePaths()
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
                await setSettingsForMandarine()
                
                await mangoSystem.initializePaths()
                await mangoSystem.initializeSystem()
                
                await plumSystem.initializePaths()
                await plumSystem.initializeSystem()
                
                await tomatoSystem.initializePaths()
                await tomatoSystem.initializeSystem()
                await setSettingsForTomato()
                
                try await directoryManager.scanSystemDirectoriesForInitialLaunch()
                
                guard let windowScene = scene as? UIWindowScene else {
                    return
                }
                
                let gamePopulationManager = GamePopulationManager(apricotSystem,
                                                                  bananaSystem,
                                                                  cherrySystem,
                                                                  cytrusSystem,
                                                                  durianSystem,
                                                                  grapeSystem,
                                                                  guavaSystem,
                                                                  kiwiSystem,
                                                                  lycheeSystem,
                                                                  mandarineSystem,
                                                                  mangoSystem,
                                                                  plumSystem,
                                                                  soursopSystem,
                                                                  strawberrySystem,
                                                                  tomatoSystem)
                let onboardingFlow = OnboardingFlow(authorizationActors, directoryManager, gamePopulationManager)
                
                window = UIWindow(windowScene: windowScene)
                guard let window else {
                    return
                }
                
                let onboardingComplete: Bool = userDefaults.bool(forKey: "folium.onboardingComplete")
                
                window.rootViewController = if onboardingComplete {
                    TabController(directoryManager: directoryManager, gamePopulationManager: gamePopulationManager)
                } else {
                    FoliumOnboardingController(window.rootViewController ?? UIViewController(), { controller in
                        await onboardingFlow.cameraAuthorization(controller)
                    })
                }
                
                window.tintColor = .systemIndigo
                window.makeKeyAndVisible()
                
                initializeUserDefaultsWithDefaultValues()
            } catch {
                print(error.localizedDescription)
            }
        }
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
    
    fileprivate func extractAndCopyResourcesFolder() {
        if let documentDirectoryURL: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let resourcesDirectoryURL: URL = documentDirectoryURL.appending(component: "Fig").appending(component: "static_assets").appending(component: "shaders-builtin")
            if FileManager.default.fileExists(atPath: resourcesDirectoryURL.path) {
                do {
                    try FileManager.default.removeItem(at: resourcesDirectoryURL)
                } catch {
                    print(#file, #function, #line, error, error.localizedDescription)
                }
            }
            
            if let resourcesZipURL: URL = Bundle.main.url(forResource: "shaders-builtin", withExtension: "zip", subdirectory: "zips") {
                unzip_file(resourcesZipURL.path, resourcesDirectoryURL.path)
                
                let macosxDirectoryURL: URL = resourcesDirectoryURL.appending(component: "__MACOSX")
                if FileManager.default.fileExists(atPath: macosxDirectoryURL.path) {
                    do {
                        try FileManager.default.removeItem(at: macosxDirectoryURL)
                    } catch {
                        print(#file, #function, #line, error, error.localizedDescription)
                    }
                }
            }
        }
    }
    
    private func initializeUserDefaultsWithDefaultValues() {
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
            ],
            .mandarine : [
                "logBios" : 0,
                "logCdrom" : 0,
                "logController" : 0,
                "logDma" : 0,
                "logGpu" : 0,
                "logGte" : 0,
                "logMdec" : 0,
                "logMemoryCard" : 0,
                "logMemoryControl" : 0,
                "logSpu" : 0,
                "logSystem" : 1,
                
                "forceNTSC" : false,
                "forceWidescreen" : false,
                "nativeTextureFormat" : true,
                "vsync" : false,
                "widescreen" : false,
                
                "pgxpEnabled" : false,
                "pgxpTextureCorrection" : true,
                "pgxpColorCorrection" : false,
                "pgxpCullingCorrection" : true,
                "pgxpPreserveProjection" : false,
                "pgxpCpuMode" : false,
                "pgxpVertexCache" : false,
                
                "multiplier" : 0,
                
                "soundEnabled" : true,
                
                "cachedInterpeter" : true,
                "extendedMemory" : false,
                "preserveState" : true,
                "timeTravel" : false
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
            "defaultSystemForLibrary" : 2,
            
            "apricotExperimentalController" : 0,
            "bananaExperimentalController" : 0,
            "cherryExperimentalController" : 0,
            "cytrusExperimentalController" : 0,
            "mandarineExperimentalController" : 0,
            "strawberryExperimentalController" : 0,
            "tomatoExperimentalController" : 0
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
    
    func setSettingsForMandarine() async {
        for setting in MandarineSettingsItems.allCases {
            switch setting {
            case .logBios:
                await mandarineSystem.setSetting(setting: .LOG_BIOS, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logCdrom:
                await mandarineSystem.setSetting(setting: .LOG_CDROM, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logController:
                await mandarineSystem.setSetting(setting: .LOG_CONTROLLER, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logDma:
                await mandarineSystem.setSetting(setting: .LOG_DMA, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logGpu:
                await mandarineSystem.setSetting(setting: .LOG_GPU, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logGte:
                await mandarineSystem.setSetting(setting: .LOG_GTE, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logMdec:
                await mandarineSystem.setSetting(setting: .LOG_MDEC, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logMemoryCard:
                await mandarineSystem.setSetting(setting: .LOG_MEMORY_CARD, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logMemoryControl:
                await mandarineSystem.setSetting(setting: .LOG_MEMORY_CONTROL, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logSpu:
                await mandarineSystem.setSetting(setting: .LOG_SPU, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .logSystem:
                await mandarineSystem.setSetting(setting: .LOG_SYSTEM, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .forceNTSC:
                await mandarineSystem.setSetting(setting: .FORCE_NTSC, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .forceWidescreen:
                await mandarineSystem.setSetting(setting: .FORCE_WIDESCREEN, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .nativeTextureFormat:
                await mandarineSystem.setSetting(setting: .NATIVE_TEXTURE_FORMAT, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .vsync:
                await mandarineSystem.setSetting(setting: .VSYNC, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .widescreen:
                await mandarineSystem.setSetting(setting: .WIDESCREEN, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .pgxpEnabled:
                await mandarineSystem.setSetting(setting: .PGXP_ENABLED, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .pgxpTextureCorrection:
                await mandarineSystem.setSetting(setting: .PGXP_TEXTURE_CORRECTION, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .pgxpColorCorrection:
                await mandarineSystem.setSetting(setting: .PGXP_COLOR_CORRECTION, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .pgxpCullingCorrection:
                await mandarineSystem.setSetting(setting: .PGXP_CULLING_CORRECTION, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .pgxpPreserveProjection:
                await mandarineSystem.setSetting(setting: .PGXP_PRESERVE_PROJECTiON, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .pgxpCpuMode:
                await mandarineSystem.setSetting(setting: .PGXP_CPU_MODE, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .pgxpVertexCache:
                await mandarineSystem.setSetting(setting: .PGXP_VERTEX_CACHE, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .multiplier:
                await mandarineSystem.setSetting(setting: .RESOLUTION, value: UserDefaults.standard.integer(forKey: setting.rawValue), index: 0)
            case .soundEnabled:
                await mandarineSystem.setSetting(setting: .SOUND_ENABLED, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .cachedInterpreter:
                await mandarineSystem.setSetting(setting: .CACHED_INTERPRETER, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .extendedMemory:
                await mandarineSystem.setSetting(setting: .EXTENDED_MEMORY, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .preserveState:
                await mandarineSystem.setSetting(setting: .PRESERVE_STATE, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            case .timeTravel:
                await mandarineSystem.setSetting(setting: .TIME_TRAVEL, value: UserDefaults.standard.bool(forKey: setting.rawValue), index: 0)
            }
        }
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
