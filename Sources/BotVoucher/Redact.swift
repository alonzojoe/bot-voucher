import CoreGraphics
import Foundation

public enum RedactError: LocalizedError, Equatable {
    case couldNotDraw
    case wordsNotFound(String)

    public var errorDescription: String? {
        switch self {
        case .couldNotDraw: "Could not draw the covered capture."
        case .wordsNotFound(let words): "Could not find \"\(words)\" on the capture, so nothing was covered."
        }
    }
}

/// A copy of the capture with every piece of text that contains the words, and every area, covered in black.
/// An area is in fractions of the capture from the top left, the same measure a tap takes.
public func redact(_ capture: CGImage, words: [String] = [], areas: [CGRect] = []) throws -> CGImage {
    let seen = try labels(in: capture)
    // A capture that still shows what the user meant to cover must not pass for a covered one.
    if let missing = words.first(where: { wanted in !seen.contains { $0.text.localizedCaseInsensitiveContains(wanted) } }) {
        throw RedactError.wordsNotFound(missing)
    }
    let found = seen.filter { label in words.contains { label.text.localizedCaseInsensitiveContains($0) } }
    // The box around recognised text is tight, so cover a little more than it.
    return try cover(found.map { $0.box.insetBy(dx: -0.01, dy: -0.005) } + areas, in: capture)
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
