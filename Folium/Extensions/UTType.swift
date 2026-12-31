//
//  UTType.swift
//  Folium
//
//  Created by Jarrod Norwell on 24/6/2026.
//

import UniformTypeIdentifiers

extension UTType {
    // Common
    static let bin = UTType(filenameExtension: "bin")
    static let chd = UTType(filenameExtension: "chd")
    static let cue = UTType(filenameExtension: "cue")
    static let img = UTType(filenameExtension: "img")
    static let iso = UTType(filenameExtension: "iso")
    static let zip = UTType(filenameExtension: "zip")
    
    // Apricot (Nintendo - Nintendo Wii-U)
    static let wud = UTType(filenameExtension: "wud")
    static let wux = UTType(filenameExtension: "wux")
    static let wua = UTType(filenameExtension: "wua")
    static let wuhb = UTType(filenameExtension: "wuhb")
    
    // Cherry (Coleco - ColecoVision)
    static let col = UTType(filenameExtension: "col")
    static let rom = UTType(filenameExtension: "rom")
    
    // Cytrus (Nintendo - Nintendo 3DS)
    static let `3ds` = UTType(filenameExtension: "3ds")
    static let cci = UTType(filenameExtension: "cci")
    static let cxi = UTType(filenameExtension: "cxi")
    
    // Durian (Bandai - WonderSwan, Bandai - WonderSwan Color)
    static let ws = UTType(filenameExtension: "ws")
    static let wsc = UTType(filenameExtension: "wsc")
    
    // Grape (Nintendo - Nintendo DS)
    static let dsi = UTType(filenameExtension: "dsi")
    static let nds = UTType(filenameExtension: "nds")
    
    // Guava (PC Engine)
    static let pce = UTType(filenameExtension: "pce")
    
    // Kiwi - (Nintendo - Game Boy, Nintendo - Game Boy Color)
    static let gb = UTType(filenameExtension: "gb")
    static let gbc = UTType(filenameExtension: "gbc")
    
    // Lychee (Nintendo - Super Nintendo Entertainment System)
    static let sfc = UTType(filenameExtension: "sfc")
    static let smc = UTType(filenameExtension: "smc")
    
    // Mango (Nintendo - Nintendo Entertainment System)
    static let nes = UTType(filenameExtension: "nes")
    
    // Plum (SEGA - SEGA Genesis, SEGA - SEGA Mega Drive)
    static let gen = UTType(filenameExtension: "gen")
    static let md = UTType(filenameExtension: "md")
    
    // Tomato (Nintendo - Game Boy Advance)
    static let gba = UTType(filenameExtension: "gba")
    
    // Strawberry (Nintendo - Nintendo Switch)
    static let nsp = UTType(filenameExtension: "nsp")
    static let xci = UTType(filenameExtension: "xci")
    
    // Banana (Sony - PlayStation Portable)
    static let cso = UTType(filenameExtension: "cso")
    static let pbp = UTType(filenameExtension: "pbp")
    
    // Fig (Sony - PlayStation Vita)
    static let vpk = UTType(filenameExtension: "vpk")
    
    // Fig (Sony - PlayStation Vita)
    // Soursop (Sony - PlayStation 3)
    static let pkg = UTType(filenameExtension: "pkg")
    static let pup = UTType(filenameExtension: "pup")
    static let rap = UTType(filenameExtension: "rap")
}

extension Array where Element == UTType {
    static let apricot: [UTType] = [.wud, .wux, .wua, .wuhb].compactMap(\.self)
    static let banana: [UTType] = [.chd, .cso, .pbp, .iso].compactMap(\.self)
    static let cherry: [UTType] = [.col, .rom].compactMap(\.self)
    static let cytrus: [UTType] = [.`3ds`, .cci, .cxi].compactMap(\.self)
    static let durian: [UTType] = [.ws, .wsc].compactMap(\.self)
    static let fig: [UTType] = [.bin, .pkg, .pup, .vpk].compactMap(\.self)
    static let grape: [UTType] = [.dsi, .nds].compactMap(\.self)
    static let guava: [UTType] = [.pce].compactMap(\.self)
    static let kiwi: [UTType] = [.gb, .gbc].compactMap(\.self)
    static let lychee: [UTType] = [.sfc, .smc].compactMap(\.self)
    static let mango: [UTType] = [.nes].compactMap(\.self)
    static let mandarine: [UTType] = [.bin, .chd, .cue, .img, .iso].compactMap(\.self)
    static let plum: [UTType] = [.gen, .md].compactMap(\.self)
    static let soursop: [UTType] = [.pkg, .pup, .rap].compactMap(\.self)
    static let strawberry: [UTType] = [.nsp, .xci].compactMap(\.self)
    static let tomato: [UTType] = [.gba].compactMap(\.self)
}
