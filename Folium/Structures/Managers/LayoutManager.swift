//
//  LayoutManager.swift
//  Folium
//
//  Created by Jarrod Norwell on 17/6/2026.
//

import UIKit

struct LayoutManager {
    static let shared: LayoutManager = LayoutManager()
    
    var library: UICollectionViewCompositionalLayout {
        let configuration: UICollectionViewCompositionalLayoutConfiguration = UICollectionViewCompositionalLayoutConfiguration()
        configuration.interSectionSpacing = 20.0

        return UICollectionViewCompositionalLayout(sectionProvider: { sectionIndex, layoutEnvironment in
            let size = layoutEnvironment.container.effectiveContentSize
            let isPortrait = size.width < size.height

            switch layoutEnvironment.traitCollection.userInterfaceIdiom {
            case .pad:
                return librarySection(itemCount: isPortrait ? 5 : 6, layoutEnvironment: layoutEnvironment, pinsHeader: true)
            case .phone:
                // The unfolded iPhone Duo has a regular-width portrait canvas.
                let itemCount = isPortrait ? (size.width >= 600.0 ? 4 : 2) : 4
                return librarySection(itemCount: itemCount, layoutEnvironment: layoutEnvironment, pinsHeader: false)
            default:
                return nil
            }
        }, configuration: configuration)
    }

    private func librarySection(
        itemCount: Int,
        layoutEnvironment: NSCollectionLayoutEnvironment,
        pinsHeader: Bool
    ) -> NSCollectionLayoutSection {
        let spacing: CGFloat = 20.0
        let horizontalInset: CGFloat = 20.0
        let availableWidth = layoutEnvironment.container.effectiveContentSize.width - (horizontalInset * 2)
        let itemWidth = (availableWidth - (spacing * CGFloat(itemCount - 1))) / CGFloat(itemCount)

        let boundaryItemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(44.0)
        )
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .absolute(itemWidth),
            heightDimension: .estimated(300.0)
        )
        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .estimated(300.0)
        )

        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: groupSize,
            repeatingSubitem: item,
            count: itemCount
        )
        group.interItemSpacing = .fixed(spacing)

        let header = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: boundaryItemSize,
            elementKind: UICollectionView.elementKindSectionHeader,
            alignment: .top
        )
        header.pinToVisibleBounds = pinsHeader

        let section = NSCollectionLayoutSection(group: group)
        section.boundarySupplementaryItems = [header]
        section.contentInsets = NSDirectionalEdgeInsets(
            top: 0.0,
            leading: horizontalInset,
            bottom: 20.0,
            trailing: horizontalInset
        )
        section.interGroupSpacing = 20.0

        return section
    }
}
