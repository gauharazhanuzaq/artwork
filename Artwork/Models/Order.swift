import Foundation

enum PaymentMethod: Int, CaseIterable {
    case creditCard = 0
    case applePay = 1

    var title: String {
        switch self {
        case .creditCard: return "Credit card"
        case .applePay: return "Apple Pay"
        }
    }
}

/// Passed forward from the cart to the checkout screen.
struct CheckoutSummary {
    let itemCount: Int
    let total: Double

    var text: String {
        let noun = itemCount == 1 ? "artwork" : "artworks"
        return "\(itemCount) \(noun) · \(total.euroFormatted)"
    }
}

/// Passed back from the checkout screen to the cart.
struct Order {
    let customerName: String
    let address: String
    let paymentMethod: PaymentMethod
    let billingSameAsShipping: Bool
    let summary: CheckoutSummary
}
