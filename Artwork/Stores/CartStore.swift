import Foundation

/// The shopping bag. A class (not a struct) because every screen must see
/// the same single bag: it has identity and shared, changing state.
@MainActor
final class CartStore {

    static let shared = CartStore()

    private(set) var items: [CartItem] = []

    var itemCount: Int {
        items.reduce(0) { $0 + $1.quantity }
    }

    var totalPrice: Double {
        items.reduce(0) { $0 + $1.totalPrice }
    }

    var isEmpty: Bool {
        items.isEmpty
    }

    /// Adds the item, or raises the quantity if the same artwork and size is already in the bag.
    func add(_ item: CartItem) {
        if let index = items.firstIndex(where: { $0.isSameProduct(as: item) }) {
            items[index].quantity += item.quantity
        } else {
            items.append(item)
        }
    }

    /// A quantity of 0 or less removes the row.
    func updateQuantity(at index: Int, to quantity: Int) {
        guard items.indices.contains(index) else { return }
        if quantity > 0 {
            items[index].quantity = quantity
        } else {
            items.remove(at: index)
        }
    }

    func removeItem(at index: Int) {
        guard items.indices.contains(index) else { return }
        items.remove(at: index)
    }

    func removeAll() {
        items.removeAll()
    }
}
