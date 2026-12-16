import UIKit

@MainActor
protocol EditProfileViewControllerDelegate: AnyObject {
    func editProfile(_ controller: EditProfileViewController, didSave profile: UserProfile)
    func editProfileDidCancel(_ controller: EditProfileViewController)
}

final class EditProfileViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var nameTextField: UITextField!
    @IBOutlet private weak var emailTextField: UITextField!
    @IBOutlet private weak var addressTextField: UITextField!
    @IBOutlet private weak var errorLabel: UILabel!

    // MARK: - Properties

    var profile: UserProfile = .empty
    weak var delegate: EditProfileViewControllerDelegate?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        nameTextField.text = profile.name
        emailTextField.text = profile.email
        addressTextField.text = profile.address
        errorLabel.isHidden = true
    }

    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        delegate?.editProfileDidCancel(self)
    }

    @IBAction private func saveTapped(_ sender: UIBarButtonItem) {
        let name = nameTextField.text?.trimmed ?? ""
        let email = emailTextField.text?.trimmed ?? ""
        let address = addressTextField.text?.trimmed ?? ""

        guard !name.isEmpty else {
            showError("Please enter your name.", focus: nameTextField)
            return
        }
        guard email.isEmpty || email.isValidEmail else {
            showError("This email doesn't look right.", focus: emailTextField)
            return
        }
        delegate?.editProfile(self, didSave: UserProfile(name: name, email: email, address: address))
    }

    // MARK: - Private

    private func showError(_ message: String, focus textField: UITextField) {
        // Focus first: becoming first responder hides the old error (textFieldDidBeginEditing).
        textField.becomeFirstResponder()
        errorLabel.text = message
        errorLabel.isHidden = false
    }
}

// MARK: - UITextFieldDelegate

extension EditProfileViewController: UITextFieldDelegate {

    func textFieldDidBeginEditing(_ textField: UITextField) {
        errorLabel.isHidden = true
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        switch textField {
        case nameTextField:
            emailTextField.becomeFirstResponder()
        case emailTextField:
            addressTextField.becomeFirstResponder()
        default:
            textField.resignFirstResponder()
        }
        return true
    }
}
