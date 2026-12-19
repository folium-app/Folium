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
        static func cherryCell(viewController: GamesController) -> UICollectionView.CellRegistration<CherryCell, CherryGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func cytrusCell(viewController: GamesController) -> UICollectionView.CellRegistration<CytrusCell, CytrusGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func durianCell(viewController: GamesController) -> UICollectionView.CellRegistration<DurianCell, DurianGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func grapeCell(viewController: GamesController) -> UICollectionView.CellRegistration<GrapeCell, GrapeGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func guavaCell(viewController: GamesController) -> UICollectionView.CellRegistration<GuavaCell, GuavaGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func kiwiCell(viewController: GamesController) -> UICollectionView.CellRegistration<KiwiCell, KiwiGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func lycheeCell(viewController: GamesController) -> UICollectionView.CellRegistration<LycheeCell, LycheeGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func mandarineCell(viewController: GamesController) -> UICollectionView.CellRegistration<MandarineCell, MandarineGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func mangoCell(viewController: GamesController) -> UICollectionView.CellRegistration<MangoCell, MangoGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func plumCell(viewController: GamesController) -> UICollectionView.CellRegistration<PlumCell, PlumGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
        
        static func tomatoCell(viewController: GamesController) -> UICollectionView.CellRegistration<TomatoCell, TomatoGame> {
            UICollectionView.CellRegistration { cell, indexPath, itemIdentifier in
                cell.configureCell(with: itemIdentifier, controller: viewController)
            }
        }
    }
}
