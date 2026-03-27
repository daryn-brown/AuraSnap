import AppKit
import CoreGraphics
import Foundation

enum LayoutEngine {
    private struct AxisSplit {
        let leadingLength: CGFloat
        let trailingLength: CGFloat
        let gap: CGFloat
    }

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
        let leftRight = horizontalSplit(in: visibleFrame, gapSize: boundedGap)
        let bottomTop = verticalSplit(in: visibleFrame, gapSize: boundedGap)

        switch command {
        case .leftHalf:
            return leftRight.leading
        case .rightHalf:
            return leftRight.trailing
        case .topHalf:
            return bottomTop.trailing
        case .bottomHalf:
            return bottomTop.leading
        case .topLeftQuarter:
            return intersectingFrame(horizontal: leftRight.leading, vertical: bottomTop.trailing)
        case .topRightQuarter:
            return intersectingFrame(horizontal: leftRight.trailing, vertical: bottomTop.trailing)
        case .bottomLeftQuarter:
            return intersectingFrame(horizontal: leftRight.leading, vertical: bottomTop.leading)
        case .bottomRightQuarter:
            return intersectingFrame(horizontal: leftRight.trailing, vertical: bottomTop.leading)
        case .maximize:
            return visibleFrame.integral
        case .centered:
            return centeredFrame(in: visibleFrame, widthRatio: 0.7, heightRatio: 0.7)
        case .restore:
            return visibleFrame.integral
        }
    }

    private nonisolated static func horizontalSplit(in rect: CGRect, gapSize: CGFloat) -> (leading: CGRect, trailing: CGRect) {
        let split = splitAxis(length: rect.width, gapSize: gapSize)
        let leading = CGRect(
            x: rect.minX,
            y: rect.minY,
            width: split.leadingLength,
            height: rect.height
        )

        let trailing = CGRect(
            x: rect.minX + split.leadingLength + split.gap,
            y: rect.minY,
            width: split.trailingLength,
            height: rect.height
        )

        return (leading.integral, trailing.integral)
    }

    private nonisolated static func verticalSplit(in rect: CGRect, gapSize: CGFloat) -> (leading: CGRect, trailing: CGRect) {
        let split = splitAxis(length: rect.height, gapSize: gapSize)
        let leading = CGRect(
            x: rect.minX,
            y: rect.minY,
            width: rect.width,
            height: split.leadingLength
        )

        let trailing = CGRect(
            x: rect.minX,
            y: rect.minY + split.leadingLength + split.gap,
            width: rect.width,
            height: split.trailingLength
        )

        return (leading.integral, trailing.integral)
    }

    private nonisolated static func intersectingFrame(horizontal: CGRect, vertical: CGRect) -> CGRect {
        CGRect(
            x: horizontal.minX,
            y: vertical.minY,
            width: horizontal.width,
            height: vertical.height
        ).integral
    }

    private nonisolated static func centeredFrame(in rect: CGRect, widthRatio: CGFloat, heightRatio: CGFloat) -> CGRect {
        let width = floor(rect.width * widthRatio)
        let height = floor(rect.height * heightRatio)
        let origin = CGPoint(
            x: rect.minX + floor((rect.width - width) / 2),
            y: rect.minY + floor((rect.height - height) / 2)
        )

        return CGRect(origin: origin, size: CGSize(width: width, height: height)).integral
    }

    private nonisolated static func splitAxis(length: CGFloat, gapSize: CGFloat) -> AxisSplit {
        let boundedGap = min(max(0, gapSize), max(0, floor(length - 2)))
        let availableLength = max(2, length - boundedGap)
        let leadingLength = floor(availableLength / 2)
        let trailingLength = availableLength - leadingLength

        return AxisSplit(
            leadingLength: leadingLength,
            trailingLength: trailingLength,
            gap: boundedGap
        )
    }
}
