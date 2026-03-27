import AppKit
import CoreGraphics
import Foundation

enum LayoutEngine {
    @MainActor
    static func visibleFrame(for windowFrame: CGRect) -> CGRect? {
        let midpoint = CGPoint(x: windowFrame.midX, y: windowFrame.midY)
        let matchingScreen = NSScreen.screens.first { screen in
            screen.frame.insetBy(dx: -1, dy: -1).contains(midpoint)
        }

        return matchingScreen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? NSScreen.screens.first?.visibleFrame
    }

    nonisolated static func targetFrame(for command: SnapCommand, visibleFrame: CGRect, gapSize: CGFloat) -> CGRect {
        let boundedGap = max(0, gapSize)

        switch command {
        case .leftHalf:
            let width = max(1, floor((visibleFrame.width - boundedGap) / 2))
            return CGRect(
                x: visibleFrame.minX,
                y: visibleFrame.minY,
                width: width,
                height: visibleFrame.height
            ).integral

        case .rightHalf:
            let width = max(1, floor((visibleFrame.width - boundedGap) / 2))
            let x = visibleFrame.maxX - width
            return CGRect(
                x: x,
                y: visibleFrame.minY,
                width: width,
                height: visibleFrame.height
            ).integral

        case .topHalf:
            let height = max(1, floor((visibleFrame.height - boundedGap) / 2))
            let y = visibleFrame.maxY - height
            return CGRect(
                x: visibleFrame.minX,
                y: y,
                width: visibleFrame.width,
                height: height
            ).integral

        case .bottomHalf:
            let height = max(1, floor((visibleFrame.height - boundedGap) / 2))
            return CGRect(
                x: visibleFrame.minX,
                y: visibleFrame.minY,
                width: visibleFrame.width,
                height: height
            ).integral
        }
    }
}
