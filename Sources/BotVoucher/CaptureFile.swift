import Foundation
import ImageIO
import UniformTypeIdentifiers

public struct CaptureFileError: LocalizedError {
    let path: String
    public var errorDescription: String? { "Could not use the capture at \(path)." }
}

/// Saves a capture as a PNG file.
public func save(_ capture: CGImage, to file: URL) throws {
    guard let png = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw CaptureFileError(path: file.path)
    }
    CGImageDestinationAddImage(png, capture, nil)
    guard CGImageDestinationFinalize(png) else { throw CaptureFileError(path: file.path) }
}
