import Foundation

struct CartItem: Codable, Hashable {
    let artwork: Artwork
    let size: PrintSize
    var quantity: Int

    var unitPrice: Double {
        artwork.price(for: size)
    }

    var totalPrice: Double {
        unitPrice * Double(quantity)
    }

    var subtitle: String {
        "\(artwork.category) / \(size.rawValue)"
    }

    func isSameProduct(as other: CartItem) -> Bool {
        artwork.id == other.artwork.id && size == other.size
    }
}
