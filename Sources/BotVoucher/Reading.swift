import CoreGraphics
import Foundation
import Vision

/// A piece of text on the phone's screen and where it is.
public struct Label: Equatable {
    public let text: String
    /// As fractions of the capture's width and height, from the top left, the same measure a tap takes.
    public let box: CGRect

    public var center: CGPoint { CGPoint(x: box.midX, y: box.midY) }
}

/// The last capture read and what was read on it. The bot looks at the phone again and again while it waits
/// for a screen, and a screen that has not changed reads the same.
private var lastRead: (pixels: Data, width: Int, height: Int, labels: [Label])?
/// How many captures were really read, so that a test can see an unchanged one was not read again.
private(set) var capturesRead = 0

/// Everything the bot can read on a capture. It only looks at the capture and never touches the phone.
public func labels(in capture: CGImage) throws -> [Label] {
    // Comparing the pixels takes under a millisecond, and reading them takes about a hundred.
    let pixels = capture.dataProvider?.data as Data?
    if let pixels, let lastRead, lastRead.width == capture.width, lastRead.height == capture.height, lastRead.pixels == pixels {
        return lastRead.labels
    }

    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    // Product names and voucher texts are not dictionary words, so keep what was actually seen.
    request.usesLanguageCorrection = false
    try VNImageRequestHandler(cgImage: capture).perform([request])
    capturesRead += 1
    let read = (request.results ?? []).compactMap { seen -> Label? in
        guard let text = seen.topCandidates(1).first?.string else { return nil }
        // Vision measures from the bottom left; the phone is tapped from the top left.
        let box = seen.boundingBox
        return Label(text: text, box: CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height))
    }
    if let pixels { lastRead = (pixels, capture.width, capture.height, read) }
    return read
}
