import Foundation

/// Paper sizes a print can be ordered in. The order matches the segmented control.
enum PrintSize: String, CaseIterable, Codable {
    case a5 = "A5"
    case a4 = "A4"
    case a3 = "A3"
    case a2 = "A2"
    case a1 = "A1"

    var priceMultiplier: Double {
        switch self {
        case .a5: return 0.75
        case .a4: return 1.0
        case .a3: return 1.25
        case .a2: return 1.75
        case .a1: return 2.5
        }
    }
}
