//
//  ThumbstickView.swift
//  Folium
//
//  Created by Jarrod Norwell on 18/6/2026.
//

import ColourKit
import ConstraintKit
import FontKit
import UIKit

class ThumbstickView : UIView {
    enum Boundary {
        /// Full diagonals report about 0.71 on each axis, like a physical thumbstick.
        case circle
        /// Full diagonals report 1 on both axes.
        case square
    }
    
    var label: UILabel? = nil

    private let gradientMask: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.type = .radial
        gradient.colors = [
            UIColor.white.cgColor,
            UIColor.white.cgColor,
            UIColor.clear.cgColor
        ]
        gradient.locations = [0.0, 0.33, 1.0]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.5)
        gradient.endPoint = CGPoint(x: 1.0, y: 1.0)
        return gradient
    }()

    /// Value reported when an axis is fully left or fully down.
    var minValue: Float
    /// Value reported when an axis is fully right or fully up.
    var maxValue: Float

    /// Shape that limits how far the stick can tilt.
    var boundary: Boundary = .circle
    
    /// Fraction of the view's radius the finger must travel to reach full tilt.
    /// Lower values need less movement.
    var travel: Float = 0.5
    
    /// Fraction of the travel around the centre that reports no movement.
    private let deadZone: Float = 0.05
    /// How far the stick may be tilted (0 to 1) for a long press to still count as a click.
    private let clickZone: Float = 0.33

    private var isClicked: Bool = false

    var didClick: (() -> Void)? = nil
    var didUnclick: (() -> Void)? = nil

    /// Called with values between `minValue` and `maxValue`.
    var didDrag: (((x: Float, y: Float)) -> Void)? = nil
    var didUndrag: (() -> Void)? = nil

    /// Stick position, always -1 to 1 on each axis regardless of `minValue` and `maxValue`.
    private(set) var normalizedPoint: (x: Float, y: Float) = (0, 0) {
        didSet {
            didDrag?(value)
        }
    }

    /// Stick position mapped to `minValue` through `maxValue`. The centre is their midpoint.
    var value: (x: Float, y: Float) {
        (x: map(normalizedPoint.x), y: map(normalizedPoint.y))
    }

    init(frame: CGRect = .zero, minValue: Float, maxValue: Float) {
        self.minValue = minValue
        self.maxValue = maxValue
        super.init(frame: frame)
        layer.mask = gradientMask

        let imageView: UIImageView = UIImageView(image: UIImage(systemName: "app.background.dotted"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.tintColor = .tertiarySystemBackground.withAlphaComponent(1 / 3)
        addSubview(imageView)

        // Pinned to the view rather than the safe area so the artwork always matches
        // the bounds used to calculate the stick position.
        imageView.top.constraint(equalTo: top).isActive = true
        imageView.left.constraint(equalTo: left).isActive = true
        imageView.bottom.constraint(equalTo: bottom).isActive = true
        imageView.right.constraint(equalTo: right).isActive = true

        let label: UILabel = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .regular(from: .title3)
        label.textColor = .label
        addSubview(label)
        self.label = label

        label.centerX.constraint(equalTo: centerX).isActive = true
        label.centerY.constraint(equalTo: centerY).isActive = true

        let gestureRecognizer: UILongPressGestureRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(longPress(_:)))
        gestureRecognizer.minimumPressDuration = 2 / 3
        // Keep the stick tracking while clicked, and recentre without delay on release.
        gestureRecognizer.cancelsTouchesInView = false
        gestureRecognizer.delaysTouchesEnded = false
        addGestureRecognizer(gestureRecognizer)
    }

    override convenience init(frame: CGRect) {
        self.init(frame: frame, minValue: -1, maxValue: 1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc func longPress(_ gestureRecognizer: UILongPressGestureRecognizer) {
        switch gestureRecognizer.state {
        case .began:
            // Holding a direction is not a click.
            guard magnitude(x: normalizedPoint.x, y: normalizedPoint.y) <= clickZone else {
                return
            }

            isClicked = true
            didClick?()
        case .ended, .cancelled, .failed:
            guard isClicked else {
                return
            }

            isClicked = false
            didUnclick?()
        default:
            break
        }
    }

    override func layoutSublayers(of layer: CALayer) {
        super.layoutSublayers(of: layer)

        // Standalone layers animate frame changes by default.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradientMask.frame = bounds
        CATransaction.commit()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        update(with: touches)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        update(with: touches)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        reset()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        reset()
    }

    private func update(with touches: Set<UITouch>) {
        guard let touch: UITouch = touches.first else {
            return
        }

        normalizedPoint = normalize(location: touch.location(in: self))
    }

    private func reset() {
        normalizedPoint = (0, 0)
        didUndrag?()
    }

    private func normalize(location: CGPoint) -> (x: Float, y: Float) {
        let halfWidth = Float(bounds.width) / 2
        let halfHeight = Float(bounds.height) / 2

        guard halfWidth > 0, halfHeight > 0, travel > 0 else {
            return (0, 0)
        }

        let x = (Float(location.x) - halfWidth) / (halfWidth * travel)
        let y = (Float(location.y) - halfHeight) / (halfHeight * travel)

        let distance = magnitude(x: x, y: y)

        guard distance > deadZone else {
            return (0, 0)
        }

        // Limit the distance, not each axis, so the angle is kept past full tilt.
        let scaled = (min(distance, 1) - deadZone) / (1 - deadZone)
        let scale = scaled / distance

        // UIKit's y axis points down, a thumbstick's points up.
        return (min(max(x * scale, -1), 1), min(max(-y * scale, -1), 1))
    }

    /// Distance from the centre, where 1 is anywhere on the boundary.
    private func magnitude(x: Float, y: Float) -> Float {
        switch boundary {
        case .circle:
            hypotf(x, y)
        case .square:
            max(abs(x), abs(y))
        }
    }
    
    private func map(_ axis: Float) -> Float {
        let centre = (minValue + maxValue) / 2
        let halfRange = (maxValue - minValue) / 2
        return centre + axis * halfRange
    }
}
