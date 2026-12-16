import UIKit

final class CheckoutViewController: UIViewController {

    // MARK: - Outlets

    @IBOutlet private weak var summaryLabel: UILabel!
    @IBOutlet private weak var nameTextField: UITextField!
    @IBOutlet private weak var addressTextField: UITextField!
    @IBOutlet private weak var paymentSegmentedControl: UISegmentedControl!
    @IBOutlet private weak var billingSwitch: UISwitch!
    @IBOutlet private weak var errorLabel: UILabel!

    // MARK: - Properties

    var summary: CheckoutSummary?
    var onOrderPlaced: ((Order) -> Void)?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        summaryLabel.text = summary?.text
        paymentSegmentedControl.applySelectedTextStyle()
        prefillFromProfile()
        errorLabel.isHidden = true
    }

    // MARK: - Actions

    @IBAction private func cancelTapped(_ sender: UIBarButtonItem) {
        dismiss(animated: true)
    }

    @IBAction private func continueTapped(_ sender: UIButton) {
        guard let name = nameTextField.text?.trimmed, !name.isEmpty else {
            showError("Please enter your full name.", focus: nameTextField)
            return
        }
        guard let address = addressTextField.text?.trimmed, !address.isEmpty else {
            showError("Please enter a shipping address.", focus: addressTextField)
            return
        }
        guard let summary,
              let paymentMethod = PaymentMethod(rawValue: paymentSegmentedControl.selectedSegmentIndex) else {
            return
        }

        let order = Order(
            customerName: name,
            address: address,
            paymentMethod: paymentMethod,
            billingSameAsShipping: billingSwitch.isOn,
            summary: summary
        )
        let onOrderPlaced = onOrderPlaced
        dismiss(animated: true) {
            onOrderPlaced?(order)
        }
    }

    // MARK: - Private

    private func prefillFromProfile() {
        let profile = ProfileStore.shared.profile
        nameTextField.text = profile.name
        addressTextField.text = profile.address
    }

    private func showError(_ message: String, focus textField: UITextField) {
        // Focus first: becoming first responder hides the old error (textFieldDidBeginEditing).
        textField.becomeFirstResponder()
        errorLabel.text = message
        errorLabel.isHidden = false
    }
}

// MARK: - UITextFieldDelegate

extension CheckoutViewController: UITextFieldDelegate {

    func textFieldDidBeginEditing(_ textField: UITextField) {
        errorLabel.isHidden = true
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === nameTextField {
            addressTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }
}
