import Foundation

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

    func add(_ item: CartItem) {
        if let index = items.firstIndex(where: { $0.isSameProduct(as: item) }) {
            items[index].quantity += item.quantity
        } else {
            items.append(item)
        }
    }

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
