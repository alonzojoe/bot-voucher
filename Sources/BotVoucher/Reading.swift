import CoreGraphics
import Vision

/// A piece of text on the phone's screen and where it is.
public struct Label: Equatable {
    public let text: String
    /// As fractions of the capture's width and height, from the top left, the same measure a tap takes.
    public let box: CGRect

    public var center: CGPoint { CGPoint(x: box.midX, y: box.midY) }
}

/// Everything the bot can read on a capture. It only looks at the capture and never touches the phone.
public func labels(in capture: CGImage) throws -> [Label] {
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    // Product names and voucher texts are not dictionary words, so keep what was actually seen.
    request.usesLanguageCorrection = false
    try VNImageRequestHandler(cgImage: capture).perform([request])
    return (request.results ?? []).compactMap { seen in
        guard let text = seen.topCandidates(1).first?.string else { return nil }
        // Vision measures from the bottom left; the phone is tapped from the top left.
        let box = seen.boundingBox
        return Label(text: text, box: CGRect(x: box.minX, y: 1 - box.maxY, width: box.width, height: box.height))
    }
}
