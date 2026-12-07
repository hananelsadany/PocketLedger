import SwiftUI
import UIKit

/// Core Animation ring: a CAShapeLayer whose strokeEnd is animated.
final class ProgressRingView: UIView {
    private let ring = CAShapeLayer()

    var progress: CGFloat = 0 {
        didSet { animate(from: oldValue) }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        ring.fillColor = nil
        ring.strokeColor = UIColor.systemBlue.cgColor
        ring.lineWidth = 10
        ring.lineCap = .round
        ring.strokeEnd = 0
        layer.addSublayer(ring)
    }

    // The size is unknown in init and changes on rotation, so build the path here.
    override func layoutSubviews() {
        super.layoutSubviews()
        ring.frame = bounds
        let radius = min(bounds.width, bounds.height) / 2 - ring.lineWidth / 2
        ring.path = UIBezierPath(
            arcCenter: CGPoint(x: bounds.midX, y: bounds.midY),
            radius: radius,
            startAngle: -.pi / 2,          // 12 o'clock (y axis points down on iOS)
            endAngle: 1.5 * .pi,
            clockwise: true
        ).cgPath
    }

    private func animate(from old: CGFloat) {
        let clamped = min(max(progress, 0), 1)

        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = ring.presentation()?.strokeEnd ?? old   // read BEFORE changing the model
        animation.toValue = clamped
        animation.duration = 0.6
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        // Set the model value too, or the ring snaps back when the animation ends.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        ring.strokeEnd = clamped
        CATransaction.commit()

        ring.add(animation, forKey: "progress")
    }
}

struct ProgressRing: UIViewRepresentable {
    var progress: Double

    func makeUIView(context: Context) -> ProgressRingView { ProgressRingView() }

    func updateUIView(_ uiView: ProgressRingView, context: Context) {
        uiView.progress = CGFloat(progress)
    }
}
