import UIKit

final class ProfileViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var initialsLabel: UILabel!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var emailLabel: UILabel!
    @IBOutlet private weak var favoritesCountLabel: UILabel!
    @IBOutlet private weak var bagCountLabel: UILabel!
    @IBOutlet private weak var ordersCountLabel: UILabel!
    @IBOutlet private weak var addressLabel: UILabel!
    @IBOutlet private weak var notificationsSwitch: UISwitch!
    @IBOutlet private weak var versionLabel: UILabel!

    // MARK: - Properties

    private let store = ProfileStore.shared

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        notificationsSwitch.isOn = store.notificationsEnabled
        versionLabel.text = appVersionText
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Counts change on other tabs, so refresh every time.
        refresh()
    }

    // MARK: - UI

    private func refresh() {
        let profile = store.profile
        initialsLabel.text = profile.initials
        nameLabel.text = profile.displayName
        emailLabel.text = profile.email.isEmpty ? "Add your email in Edit profile" : profile.email
        addressLabel.text = profile.address.isEmpty ? "No shipping address yet" : profile.address
        favoritesCountLabel.text = String(FavoritesStore.shared.artworks.count)
        bagCountLabel.text = String(CartStore.shared.itemCount)
        ordersCountLabel.text = String(store.orderCount)
    }

    private var appVersionText: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return "ArtHome \(version) · Data: Cleveland Museum of Art"
    }

    // MARK: - Actions

    @IBAction private func editProfileTapped(_ sender: UIButton) {
        let editor = UIStoryboard.main.instantiate(EditProfileViewController.self)
        editor.profile = store.profile          // forward
        editor.delegate = self                  // back
        present(UINavigationController(rootViewController: editor), animated: true)
    }

    @IBAction private func favoritesTapped(_ sender: UIButton) {
        let list = UIStoryboard.main.instantiate(ArtworkListViewController.self)
        list.source = .favorites
        navigationController?.pushViewController(list, animated: true)
    }

    @IBAction private func bagTapped(_ sender: UIButton) {
        let cart = UIStoryboard.main.instantiate(CartViewController.self)
        navigationController?.pushViewController(cart, animated: true)
    }

    @IBAction private func notificationsChanged(_ sender: UISwitch) {
        store.notificationsEnabled = sender.isOn
    }
}

// MARK: - EditProfileViewControllerDelegate

extension ProfileViewController: EditProfileViewControllerDelegate {

    func editProfile(_ controller: EditProfileViewController, didSave profile: UserProfile) {
        store.update(profile)
        refresh()
        controller.dismiss(animated: true)
    }

    func editProfileDidCancel(_ controller: EditProfileViewController) {
        controller.dismiss(animated: true)
    }
}
