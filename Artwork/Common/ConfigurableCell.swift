import UIKit

@MainActor
protocol ConfigurableCell: AnyObject {
    associatedtype Model
    static var reuseIdentifier: String { get }
    func configure(with model: Model)
}

extension ConfigurableCell {
    static var reuseIdentifier: String {
        String(describing: self)
    }
}

extension UITableView {
    func dequeueCell<Cell: UITableViewCell & ConfigurableCell>(
        _ type: Cell.Type,
        for indexPath: IndexPath
    ) -> Cell {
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
