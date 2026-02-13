import Foundation
import SwiftUI

struct MarkerInfo: Identifiable {
    let id = UUID()
    let name: String
    let frame: CGFloat
}

struct ErrorEntry: Identifiable {
    let id = UUID()
    let timestamp: Date
    let message: String
    let level: ErrorLevel

    enum ErrorLevel: String {
        case error = "Error"
        case warning = "Warning"
        case info = "Info"
    }
}

class LottieViewModel: ObservableObject {
    @Published var animationData: Data?
    @Published var rawJSON: String = ""
    @Published var isPlaying: Bool = false
    @Published var isScrubbing: Bool = false
    @Published var currentFrame: CGFloat = 0
    @Published var totalFrames: CGFloat = 0
    @Published var duration: TimeInterval = 0
    @Published var fps: CGFloat = 0
    @Published var progress: CGFloat = 0
    @Published var speed: CGFloat = 1.0
    @Published var loopEnabled: Bool = true
    @Published var fileName: String = "No file loaded"
    @Published var layers: [LottieLayerInfo] = []
    @Published var errors: [ErrorEntry] = []
    @Published var animationWidth: CGFloat = 0
    @Published var animationHeight: CGFloat = 0
    @Published var lottieVersion: String = ""
    @Published var markers: [MarkerInfo] = []
    @Published var animationName: String = ""
    @Published var needsReload: Bool = false

    func loadBundledSample() {
        guard let url = Bundle.main.url(forResource: "sample_animation", withExtension: "json") else {
            addError("Bundled sample_animation.json not found")
            return
        }
        do {
            let data = try Data(contentsOf: url)
            loadFromData(data, fileName: "sample_animation.json")
        } catch {
            addError("Failed to load bundled sample: \(error.localizedDescription)")
        }
    }

    func loadFromFile(url: URL) {
        let accessing = url.startAccessingSecurityScopedResource()
        defer {
            if accessing { url.stopAccessingSecurityScopedResource() }
        }
        do {
            let data = try Data(contentsOf: url)
            loadFromData(data, fileName: url.lastPathComponent)
        } catch {
            addError("Failed to read file: \(error.localizedDescription)")
        }
    }

    func loadFromURL(_ urlString: String) {
        guard let url = URL(string: urlString) else {
            addError("Invalid URL: \(urlString)")
            return
        }
        addInfo("Fetching animation from URL...")
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.addError("Network error: \(error.localizedDescription)")
                    return
                }
                guard let data = data else {
                    self?.addError("No data received from URL")
                    return
                }
                self?.loadFromData(data, fileName: url.lastPathComponent)
            }
        }.resume()
    }

    func loadFromData(_ data: Data, fileName: String) {
        self.animationData = data
        self.fileName = fileName
        self.isPlaying = false
        self.progress = 0
        self.currentFrame = 0
        self.needsReload = true

        parseJSON(data)
        addInfo("Loaded: \(fileName) (\(data.count) bytes)")
    }

    func addError(_ message: String) {
        errors.append(ErrorEntry(timestamp: Date(), message: message, level: .error))
    }

    func addWarning(_ message: String) {
        errors.append(ErrorEntry(timestamp: Date(), message: message, level: .warning))
    }

    func addInfo(_ message: String) {
        errors.append(ErrorEntry(timestamp: Date(), message: message, level: .info))
    }

    func clearErrors() {
        errors.removeAll()
    }

    func stop() {
        isPlaying = false
        progress = 0
        currentFrame = 0
    }

    // MARK: - JSON Parsing

    private func parseJSON(_ data: Data) {
        do {
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                addError("Invalid JSON: root is not a dictionary")
                return
            }

            // Pretty-print JSON
            let prettyData = try JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys])
            self.rawJSON = String(data: prettyData, encoding: .utf8) ?? ""

            // Extract metadata
            self.lottieVersion = json["v"] as? String ?? "Unknown"
            self.animationName = json["nm"] as? String ?? ""
            self.animationWidth = (json["w"] as? NSNumber)?.doubleValue.toCGFloat ?? 0
            self.animationHeight = (json["h"] as? NSNumber)?.doubleValue.toCGFloat ?? 0
            self.fps = (json["fr"] as? NSNumber)?.doubleValue.toCGFloat ?? 0

            let inPoint = (json["ip"] as? NSNumber)?.doubleValue.toCGFloat ?? 0
            let outPoint = (json["op"] as? NSNumber)?.doubleValue.toCGFloat ?? 0
            self.totalFrames = outPoint - inPoint
            self.duration = fps > 0 ? TimeInterval(totalFrames / fps) : 0

            // Parse layers
            if let layersArray = json["layers"] as? [[String: Any]] {
                self.layers = parseLayers(layersArray)
            } else {
                self.layers = []
                addWarning("No layers found in animation")
            }

            // Parse markers
            if let markersArray = json["markers"] as? [[String: Any]] {
                self.markers = markersArray.compactMap { marker in
                    guard let name = marker["cm"] as? String,
                          let frame = (marker["tm"] as? NSNumber)?.doubleValue.toCGFloat else { return nil }
                    return MarkerInfo(name: name, frame: frame)
                }
            } else {
                self.markers = []
            }

            // Check for assets
            if let assets = json["assets"] as? [[String: Any]], !assets.isEmpty {
                addInfo("Animation contains \(assets.count) asset(s)")
            }

        } catch {
            addError("JSON parsing error: \(error.localizedDescription)")
            self.rawJSON = String(data: data, encoding: .utf8) ?? "<binary data>"
        }
    }

    private func parseLayers(_ layersArray: [[String: Any]]) -> [LottieLayerInfo] {
        return layersArray.map { layerDict in
            let name = layerDict["nm"] as? String ?? "Unnamed"
            let typeRaw = (layerDict["ty"] as? NSNumber)?.intValue ?? -1
            let type = LottieLayerInfo.LayerType.from(rawValue: typeRaw)
            let index = (layerDict["ind"] as? NSNumber)?.intValue ?? 0
            let inPoint = (layerDict["ip"] as? NSNumber)?.doubleValue.toCGFloat ?? 0
            let outPoint = (layerDict["op"] as? NSNumber)?.doubleValue.toCGFloat ?? 0

            // Parse shape count for shape layers
            var shapeCount = 0
            if let shapes = layerDict["shapes"] as? [[String: Any]] {
                shapeCount = shapes.count
            }

            // Parse children (for precomp layers, children would come from assets)
            var children: [LottieLayerInfo] = []
            if type == .precomp, let refId = layerDict["refId"] as? String {
                children = [LottieLayerInfo(
                    name: "-> \(refId)",
                    type: .null,
                    index: 0,
                    inPoint: inPoint,
                    outPoint: outPoint,
                    shapeCount: 0,
                    children: []
                )]
            }

            return LottieLayerInfo(
                name: name,
                type: type,
                index: index,
                inPoint: inPoint,
                outPoint: outPoint,
                shapeCount: shapeCount,
                children: children
            )
        }
    }
}

private extension Double {
    var toCGFloat: CGFloat { CGFloat(self) }
}
