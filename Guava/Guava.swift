//
//  Guava.swift
//  Guava
//
//  Created by Jarrod Norwell on 9/12/2026.
//

import Foundation

public enum GuavaButton : UInt32, Codable {
    case up = 0x001,
         down = 0x002,
         left = 0x004,
         right = 0x008,
         select = 0x010,
         run = 0x020,
         i = 0x040,
         ii = 0x080
    
    var uint32: UInt32 { rawValue }
}

public class GuavaCommon {
    public init() {}
    
    public static var documentDirectoryURL: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }
    
    public static var guavaDirectoryURL: String? {
        if let documentDirectoryURL {
            documentDirectoryURL.appending(component: "Guava").path
        } else {
            nil
        }
    }
}

public actor GuavaSystem {
    private var fileManager: FileManager = .default
    
    public init() {}
    
    public func printAbout() {
        guava.print_about()
    }
    
    public func initializePaths() {
        struct PCEngineSystemFile {
            let `extension`, name: String
            
            var concat: String {
                "\(name).\(`extension`)"
            }
        }
        
        let filesWithExtensions = [
            PCEngineSystemFile(extension: "pce", name: "gecard"),
            PCEngineSystemFile(extension: "pce", name: "syscard3")
        ]
        
        for filesWithExtension in filesWithExtensions {
            if let url = Bundle.main.url(forResource: filesWithExtension.name, withExtension: filesWithExtension.`extension`, subdirectory: "system_files/pcengine") {
                let to = URL.documentsDirectory.appending(component: "Guava").appending(component: "system_data").appending(component: filesWithExtension.concat)
                if !fileManager.fileExists(atPath: to.path) {
                    do {
                        try fileManager.copyItem(at: url, to: to)
                    } catch {
                        print(#file, #function, #line, error, error.localizedDescription)
                    }
                }
            }
        }
        
        guava.initialize_paths()
    }
    
    public func initializeSystem() {
        guava.initialize_system()
    }
    
    public func destroySystem() {
        guava.destroy_system()
    }
    
    public func insertDisc(at url: URL) {
        guava.insert_disc(std.string(url.path))
    }
    
    public func set(change: Bool = false, isRunning: Bool = false) {
        if change {
            running = isRunning
        }
    }
    
    public var running: Bool {
        get {
            guava.is_running()
        }
        set {
            guava.is_running(true, newValue)
        }
    }
    
    public func set(change: Bool = false, isPaused: Bool = false) {
        if change {
            paused = isPaused
        }
    }
    
    public var paused: Bool {
        get {
            guava.is_paused()
        }
        set {
            guava.is_paused(true, newValue)
        }
    }
    
    
    public func start() {
        guava.start()
    }
    
    public func stop() {
        guava.stop()
    }
    
    
    public var framebufferHeight: Int32 {
        guava.framebuffer_height()
    }
    
    public var framebufferWidth: Int32 {
        guava.framebuffer_width()
    }
    
    
    public nonisolated func press(button: GuavaButton, index: Int32 = 0) {
        guava.press_button(button.uint32)
    }
    
    public nonisolated func release(button: GuavaButton, index: Int32 = 0) {
        guava.release_button(button.uint32)
    }
    
    
    public nonisolated func audioBuffer(callback: guava.AudioVideoBufferCallback) {
        guava.audio_buffer_callback(callback)
    }
    
    public nonisolated func videoBuffer(callback: guava.AudioVideoBufferCallback) {
        guava.video_buffer_callback(callback)
    }
    
    
    public func setContext(context: UnsafeMutableRawPointer) {
        guava.set_context(context)
    }
    
    
    public nonisolated func boxartURLString(for url: URL) -> String? {
        var title: String = url.deletingPathExtension().lastPathComponent
        title = title.replacingOccurrences(of: "&", with: "_")
        
        let repository: String = "https://raw.githubusercontent.com/libretro/libretro-thumbnails"
        let path: String = "NEC - PC Engine - TurboGrafx 16/Named_Boxarts"
        
        return "\(repository)/refs/heads/master/\(path)/\(title).png"
    }
    
    
    public nonisolated func saveStatePath(for index: Int) -> String {
        String(guava.save_state_path(Int32(index)))
    }
    
    public func saveStateExists(for index: Int) -> Bool {
        guava.save_state_exists(Int32(index))
    }
    
    public func saveStateLoad(for index: Int) {
        guava.load_state(Int32(index))
    }
    
    public func saveStateSave(for index: Int) {
        guava.save_state(Int32(index))
    }
}
