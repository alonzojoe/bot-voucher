import CoreGraphics
import Foundation

public enum RedactError: LocalizedError, Equatable {
    case couldNotDraw

    public var errorDescription: String? {
        switch self {
        case .couldNotDraw: "Could not draw the covered capture."
        }
    }
}

/// A copy of the capture with every piece of text that contains the words covered in black.
public func redact(_ capture: CGImage, words: [String]) throws -> CGImage {
    let found = try labels(in: capture).filter { label in
        words.contains { label.text.localizedCaseInsensitiveContains($0) }
    }
    // The box around recognised text is tight, so cover a little more than it.
    return try cover(found.map { $0.box.insetBy(dx: -0.01, dy: -0.005) }, in: capture)
}

private func cover(_ areas: [CGRect], in capture: CGImage) throws -> CGImage {
    let width = CGFloat(capture.width)
    let height = CGFloat(capture.height)
    guard
        let canvas = CGContext(
            data: nil, width: capture.width, height: capture.height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { throw RedactError.couldNotDraw }
    canvas.draw(capture, in: CGRect(x: 0, y: 0, width: width, height: height))
    canvas.setFillColor(CGColor(gray: 0, alpha: 1))
    for area in areas {
        // Core Graphics measures from the bottom left, and an area is measured from the top left.
        canvas.fill(
            CGRect(
                x: area.minX * width, y: (1 - area.maxY) * height,
                width: area.width * width, height: area.height * height))
    }
    guard let covered = canvas.makeImage() else { throw RedactError.couldNotDraw }
    return covered
}
