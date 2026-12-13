import UIKit

/// "Art styles" tab: a searchable list of styles. Tapping one opens its artworks.
final class ArtStylesViewController: UIViewController {

    private enum Segue {
        static let showArtworks = "showArtworks"
    }

    // MARK: - Outlets

    @IBOutlet private weak var searchTextField: UITextField!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var noResultsLabel: UILabel!

    // MARK: - Properties

    private var visibleStyles = ArtStyle.allCases

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.rowHeight = UITableView.automaticDimension
        configureSearchIcon()
    }

    // MARK: - Public

    /// Used by the search button on the Home screen.
    func focusSearch() {
        loadViewIfNeeded()
        searchTextField.becomeFirstResponder()
    }

    // MARK: - Actions

    @IBAction private func searchTextChanged(_ sender: UITextField) {
        let text = sender.text?.trimmed ?? ""
        visibleStyles = text.isEmpty ? ArtStyle.allCases : ArtStyle.allCases.filter { $0.matches(text) }
        noResultsLabel.isHidden = !visibleStyles.isEmpty
        tableView.reloadData()
    }

    // MARK: - Navigation

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        guard segue.identifier == Segue.showArtworks,
              let list = segue.destination as? ArtworkListViewController,
              let style = sender as? ArtStyle else { return }
        list.source = .remote(title: style.title, query: style.query)
    }

    // MARK: - Private

    private func configureSearchIcon() {
        let icon = UIImageView(image: UIImage(systemName: "magnifyingglass"))
        icon.tintColor = .tintColor
        icon.contentMode = .center
        icon.frame = CGRect(x: 0, y: 0, width: 40, height: 20)
        searchTextField.leftView = icon
        searchTextField.leftViewMode = .always
    }
}

// MARK: - UITableViewDataSource

extension ArtStylesViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        visibleStyles.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(ArtStyleCell.self, for: indexPath)
        cell.configure(with: visibleStyles[indexPath.row])
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ArtStylesViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        searchTextField.resignFirstResponder()
        performSegue(withIdentifier: Segue.showArtworks, sender: visibleStyles[indexPath.row])
    }
}

// MARK: - UITextFieldDelegate

extension ArtStylesViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
