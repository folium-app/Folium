//
//  GenericGameCell.swift
//  Folium
//
//  Created by Jarrod Norwell on 25/12/2026.
//

import ConstraintKit
import Foundation
import UniformTypeIdentifiers
import UIKit

import Mandarine
import VionBridge

final class GenericGameCell : GameCell {
    override func configureCell(with item: LibraryItem, for controller: GamesController) {
        self.item = item
        guard let visualEffectView, let imageView, let backgroundImageView, let label, let secondaryLabel, let button else {
            return
        }
        
        var artworkDirectoryURL, customArtworkURL, defaultArtworkURL: URL
        
        var boxartData: Data?
        var boxartPath: String?
        var cgImage: CGImage?
        
        var text = "Unknown"
        var secondaryText = "Unknown • Unknown"
        
        var system: System
        
        switch item {
        case .apricot(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            cgImage = item.gameDetails.cgImage
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .banana(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartData = item.gameDetails.boxartData
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width, multiplier: 5 / 9).isActive = true
        case .cherry(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width, multiplier: 1200 / 900).isActive = true
        case .cytrus(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartData = item.gameDetails.boxartData
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .durian(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width, multiplier: 742 / 512).isActive = true
        case .fig(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.applicationEntryDetails.lowercasedTitleWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.applicationEntryDetails.lowercasedTitleWithoutSpaces).png")
            
            boxartPath = item.applicationEntryDetails.iconPath
            
            text = item.applicationEntryDetails.title
            secondaryText = "\(item.applicationEntryDetails.formattedSize) • \(item.applicationEntryDetails.applicationVersion)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .grape(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            cgImage = item.gameDetails.cgImage
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .guava(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .kiwi(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .lychee(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width, multiplier: 187 / 256).isActive = true
        case .mandarine(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .mango(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width, multiplier: 704 / 512).isActive = true
        case .plum(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width, multiplier: 2000 / 1400).isActive = true
        case .soursop(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartData = item.gameDetails.boxartData
            
            text = item.gameDetails.title
            secondaryText = item.gameDetails.secondaryTitle
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .strawberry(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartData = item.gameDetails.boxartData
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        case .tomato(let item):
            artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
            
            boxartPath = item.gameDetails.boxartPath
            
            text = item.gameDetails.title
            secondaryText = "\(item.fileDetails.formattedSize) • \(item.fileDetails.uppercasedFileExtension)"
            
            system = item.system
            
            visualEffectView.height.constraint(equalTo: contentView.salg.width).isActive = true
        }
        
        hasCustomArtwork = FileManager.default.fileExists(atPath: customArtworkURL.path)
        hasDefaultArtwork = FileManager.default.fileExists(atPath: defaultArtworkURL.path)
        
        imageView.image = nil
        backgroundImageView.image = imageView.image
        if hasCustomArtwork {
            imageView.image = UIImage(contentsOfFile: customArtworkURL.path)
            backgroundImageView.image = imageView.image
        } else if hasDefaultArtwork {
            imageView.image = UIImage(contentsOfFile: defaultArtworkURL.path)
            backgroundImageView.image = imageView.image
        } else {
            if let boxartData {
                if system == .cytrus {
                    if let image = boxartData.decodeRGB565(width: 48, height: 48) {
                        imageView.image = image
                        backgroundImageView.image = imageView.image
                    }
                } else if system == .banana || system == .soursop || system == .strawberry {
                    if let image = UIImage(data: boxartData) {
                        imageView.image = image
                        backgroundImageView.image = image
                    }
                }
            } else if let boxartPath {
                if system == .fig {
                    imageView.image = UIImage(contentsOfFile: boxartPath)
                    backgroundImageView.image = imageView.image
                } else {
                    if let url = URL(string: boxartPath) {
                        _ = Task {
                            do {
                                let (data, _) = try await URLSession.shared.data(from: url)
                                if let image: UIImage = UIImage(data: data) {
                                    imageView.image = image
                                    try data.write(to: defaultArtworkURL)
                                } else {
                                    imageView.image = nil
                                }
                            } catch {
                                imageView.image = nil
                            }
                        }
                    }
                }
            } else if let cgImage {
                imageView.image = UIImage(cgImage: cgImage)
                backgroundImageView.image = imageView.image
            } else {
                imageView.image = nil
                backgroundImageView.image = imageView.image
            }
        }
        
        label.text = text
        secondaryLabel.text = secondaryText
        
        button.menu = UIMenu(children: [
            UIDeferredMenuElement.uncached { completion in
                var artworkChildren: [UIMenuElement] = [
                    UIAction(title: "Import", image: UIImage(systemName: "arrow.down.circle")) { action in
                        let documentPickerController = UIImagePickerController()
                        documentPickerController.mediaTypes = [UTType.image.identifier]
                        documentPickerController.delegate = self
                        documentPickerController.modalPresentationStyle = .fullScreen
                        documentPickerController.sourceType = .photoLibrary
                        controller.present(documentPickerController, animated: true)
                    }
                ]
                
                if self.hasCustomArtwork {
                    artworkChildren.append(UIAction(title: "Delete", image: UIImage(systemName: "minus.circle"), attributes: .destructive) { action in
                        do {
                            try FileManager.default.removeItem(at: customArtworkURL)
                        } catch {
                            if #available(iOS 17.5, *) {
                                UINotificationFeedbackGenerator(view: self).notificationOccurred(.error)
                            } else {
                                UINotificationFeedbackGenerator().notificationOccurred(.error)
                            }
                        }
                        
                        self.hasCustomArtwork = FileManager.default.fileExists(atPath: customArtworkURL.path)
                        
                        Task.detached {
                            await controller.populateGames()
                        }
                    })
                }
                
                completion([
                    UIMenu(title: "Artwork", image: UIImage(systemName: "photo"), children: artworkChildren),
                    UIMenu(options: .displayInline, children: [
                        UIAction(title: "Delete", image: UIImage(systemName: "minus.circle"), attributes: .destructive) { action in
                            do {
                                switch item {
                                case .apricot(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .banana(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .cherry(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .cytrus(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .durian(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .fig(let item):
                                    delete_app(std.string(item.applicationEntryDetails.path))
                                case .grape(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .guava(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .kiwi(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .lychee(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .mandarine(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    for file in item.actorSystem.files(from: item.fileDetails.url) {
                                        try self.fileManager.removeItem(at: parentDirectoryURL.appending(component: file))
                                    }
                                    
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .mango(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .plum(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .soursop(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .strawberry(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                case .tomato(let item):
                                    let parentDirectoryURL: URL = item.fileDetails.url.deletingLastPathComponent()
                                    try self.fileManager.removeItem(at: item.fileDetails.url)
                                    
                                    if parentDirectoryURL.lastPathComponent != "games" {
                                        try self.fileManager.removeItem(at: parentDirectoryURL)
                                    }
                                }
                                
                                Task.detached {
                                    await controller.populateGames()
                                }
                            } catch {
                                if #available(iOS 17.5, *) {
                                    UINotificationFeedbackGenerator(view: self).notificationOccurred(.error)
                                } else {
                                    UINotificationFeedbackGenerator().notificationOccurred(.error)
                                }
                            }
                        }
                    ])
                ])
            }
        ])
    }
}

extension GenericGameCell : UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        guard let image = info[.originalImage] as? UIImage else {
            return
        }
        
        guard let imageView, let backgroundImageView, let item else {
            return
        }
        
        var customArtworkURL, defaultArtworkURL: URL
        switch item {
        case .apricot(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .banana(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .cherry(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .cytrus(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .durian(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .fig(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.applicationEntryDetails.lowercasedTitleWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.applicationEntryDetails.lowercasedTitleWithoutSpaces).png")
        case .grape(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .guava(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .kiwi(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .lychee(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .mandarine(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .mango(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .plum(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .soursop(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .strawberry(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        case .tomato(let item):
            let artworkDirectoryURL = URL.documentsDirectory.appending(component: item.system.string).appending(component: "artworks")
            customArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces)_custom.png")
            defaultArtworkURL = artworkDirectoryURL.appending(component: "\(item.fileDetails.lowercasedFileNameWithoutSpaces).png")
        }
        
        do {
            if self.hasCustomArtwork {
                try FileManager.default.removeItem(at: customArtworkURL)
            }
            
            if image.valid, let data = image.pngData() {
                try data.write(to: customArtworkURL)
            }
            
            imageView.image = UIImage(contentsOfFile: customArtworkURL.path)
            backgroundImageView.image = imageView.image
        } catch {
            imageView.image = if hasDefaultArtwork {
                UIImage(contentsOfFile: defaultArtworkURL.path)
            } else {
                nil
            }
            backgroundImageView.image = imageView.image
        }
        
        hasCustomArtwork = FileManager.default.fileExists(atPath: customArtworkURL.path)
        hasDefaultArtwork = FileManager.default.fileExists(atPath: defaultArtworkURL.path)
        
        picker.dismiss(animated: true)
    }
}
