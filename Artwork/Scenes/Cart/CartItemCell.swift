import UIKit

/// Tells the cart which row's quantity buttons were tapped.
@MainActor
protocol CartItemCellDelegate: AnyObject {
    func cartItemCell(_ cell: CartItemCell, didChangeQuantityBy delta: Int)
}

final class CartItemCell: UITableViewCell {

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var quantityLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!

    // MARK: - Properties

    weak var delegate: CartItemCellDelegate?

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        artworkImageView.cancelArtworkImage()
        delegate = nil
    }

    // MARK: - Actions

    @IBAction private func decreaseTapped(_ sender: UIButton) {
        delegate?.cartItemCell(self, didChangeQuantityBy: -1)
    }

    @IBAction private func increaseTapped(_ sender: UIButton) {
        delegate?.cartItemCell(self, didChangeQuantityBy: 1)
    }
}

// MARK: - ConfigurableCell

extension CartItemCell: ConfigurableCell {
    func configure(with item: CartItem) {
        titleLabel.text = item.artwork.title
        subtitleLabel.text = item.subtitle
        quantityLabel.text = String(item.quantity)
        priceLabel.text = item.totalPrice.euroFormatted
        artworkImageView.setArtworkImage(from: item.artwork.imageURL)
    }
}
