import Foundation

struct LottieLayerInfo: Identifiable {
    let id = UUID()
    let name: String
    let type: LayerType
    let index: Int
    let inPoint: CGFloat
    let outPoint: CGFloat
    let shapeCount: Int
    let children: [LottieLayerInfo]

    enum LayerType: String {
        case precomp = "Precomp"
        case solid = "Solid"
        case image = "Image"
        case null = "Null"
        case shape = "Shape"
        case text = "Text"
        case unknown = "Unknown"

        var iconName: String {
            switch self {
            case .precomp: return "rectangle.on.rectangle"
            case .solid: return "rectangle.fill"
            case .image: return "photo"
            case .null: return "circle.dashed"
            case .shape: return "scribble.variable"
            case .text: return "textformat"
            case .unknown: return "questionmark.circle"
            }
        }

        static func from(rawValue: Int) -> LayerType {
            switch rawValue {
            case 0: return .precomp
            case 1: return .solid
            case 2: return .image
            case 3: return .null
            case 4: return .shape
            case 5: return .text
            default: return .unknown
            }
        }
    }
}
