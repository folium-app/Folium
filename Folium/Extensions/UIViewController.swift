//
//  UIViewController.swift
//  Folium
//
//  Created by Jarrod Norwell on 23/6/2026.
//

import UIKit

extension UIViewController {
    var windowScene: UIWindowScene? {
        guard let window: UIWindow = view.window else {
            return nil
        }
        return window.windowScene
    }
    
    func notifySuccess() {
        if #available(iOS 17.5, *) {
            UINotificationFeedbackGenerator(view: view).notificationOccurred(.success)
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}
