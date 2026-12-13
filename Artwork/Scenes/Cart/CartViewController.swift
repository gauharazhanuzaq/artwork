import UIKit

/// "Your art": the bag, with quantities, total and checkout.
final class CartViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var totalLabel: UILabel!
    @IBOutlet private weak var checkoutButton: UIButton!
    @IBOutlet private weak var emptyStateLabel: UILabel!

    // MARK: - Properties

    private let store = CartStore.shared

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.rowHeight = UITableView.automaticDimension
        refresh()
    }

    // MARK: - UI

    private func refresh() {
        tableView.reloadData()
        totalLabel.text = store.totalPrice.euroFormatted
        emptyStateLabel.isHidden = !store.isEmpty
        checkoutButton.isEnabled = !store.isEmpty
        checkoutButton.alpha = store.isEmpty ? 0.5 : 1
    }

    // MARK: - Actions

    @IBAction private func checkoutTapped(_ sender: UIButton) {
        let checkout = UIStoryboard.main.instantiate(CheckoutViewController.self)
        // Forward: what is being ordered. Back: the placed order, through a closure.
        checkout.summary = CheckoutSummary(itemCount: store.itemCount, total: store.totalPrice)
        checkout.onOrderPlaced = { [weak self] order in
            self?.handleOrderPlaced(order)
        }
        present(UINavigationController(rootViewController: checkout), animated: true)
    }

    private func handleOrderPlaced(_ order: Order) {
        store.removeAll()
        refresh()
        showAlert(
            title: "Thank you, \(order.customerName)!",
            message: "\(order.summary.text) paid with \(order.paymentMethod.title). "
                + "Your art is on its way to \(order.address)."
        )
    }
}

// MARK: - UITableViewDataSource

extension CartViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        store.items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(CartItemCell.self, for: indexPath)
        cell.configure(with: store.items[indexPath.row])
        cell.delegate = self
        return cell
    }

    func tableView(
        _ tableView: UITableView,
        commit editingStyle: UITableViewCell.EditingStyle,
        forRowAt indexPath: IndexPath
    ) {
        guard editingStyle == .delete else { return }
        store.removeItem(at: indexPath.row)
        refresh()
    }
}

// MARK: - CartItemCellDelegate

extension CartViewController: CartItemCellDelegate {

    func cartItemCell(_ cell: CartItemCell, didChangeQuantityBy delta: Int) {
        guard let indexPath = tableView.indexPath(for: cell),
              store.items.indices.contains(indexPath.row) else { return }
        let newQuantity = store.items[indexPath.row].quantity + delta
        store.updateQuantity(at: indexPath.row, to: newQuantity)
        refresh()
    }
}
