import UIKit

final class HeroCell: UICollectionViewCell {

    // MARK: - Outlets

    @IBOutlet private weak var artworkImageView: UIImageView!

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        artworkImageView.cancelArtworkImage()
    }
}

// MARK: - ConfigurableCell

extension HeroCell: ConfigurableCell {
    func configure(with artwork: Artwork) {
        artworkImageView.setArtworkImage(from: artwork.imageURL)
        accessibilityLabel = "\(artwork.title), \(artwork.artistName)"
    }
}
