import UIKit

/// Every custom cell in the app conforms to this, so dequeuing and configuring
/// looks the same everywhere. Conforming types: HeroCell, ArtworkCardCell,
/// ArtworkRowCell, ArtStyleCell, CartItemCell.
@MainActor
protocol ConfigurableCell: AnyObject {
    associatedtype Model
    static var reuseIdentifier: String { get }
    func configure(with model: Model)
}

extension ConfigurableCell {
    /// The prototype cell's identifier in Main.storyboard equals the class name.
    static var reuseIdentifier: String {
        String(describing: self)
    }
}

extension UITableView {
    func dequeueCell<Cell: UITableViewCell & ConfigurableCell>(
        _ type: Cell.Type,
        for indexPath: IndexPath
    ) -> Cell {
        // Force cast is allowed here: the identifier always belongs to our own cell class.
        dequeueReusableCell(withIdentifier: Cell.reuseIdentifier, for: indexPath) as! Cell
    }
}

extension UICollectionView {
    func dequeueCell<Cell: UICollectionViewCell & ConfigurableCell>(
        _ type: Cell.Type,
        for indexPath: IndexPath
    ) -> Cell {
        dequeueReusableCell(withReuseIdentifier: Cell.reuseIdentifier, for: indexPath) as! Cell
    }
}
