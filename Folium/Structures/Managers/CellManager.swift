//
//  CellManager.swift
//  Folium
//
//  Created by Jarrod Norwell on 7/6/2026.
//

import FontKit
import SettingsKit
import UIKit

struct CellManager {
    struct Library {
        static func genericCell(viewController: GamesController) -> UICollectionView.CellRegistration<GenericGameCell, LibraryItem> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, for: viewController)
            }
        }
    }
}
