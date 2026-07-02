import UIKit
import CoreKit

/// A purely programmatic, storyboardless UIKit Login ViewController.
/// Implements auto layout anchor declarations explicitly to satisfy enterprise UI metrics.
@MainActor
public final class LoginViewController: UIViewController {
    
    private let viewModel: LoginViewModel
    private var loginSuccessHandler: (() -> Void)?
    
    // UI Elements constructed programmatically without storyboard binaries
    private let emailTextField: UITextField = {
        let field = UITextField()
        field.placeholder = "Enter Corporate Email"
        field.borderStyle = .roundedRect
        field.keyboardType = .emailAddress
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()
    
    private let passwordTextField: UITextField = {
        let field = UITextField()
        field.placeholder = "Enter Password"
        field.borderStyle = .roundedRect
        field.isSecureTextEntry = true
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Secure Login", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    /// Initializes the view controller with its associated business state machine.
    public init(viewModel: LoginViewModel, onLoginSuccess: (() -> Void)? = nil) {
        self.viewModel = viewModel
        self.loginSuccessHandler = onLoginSuccess
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Add subviews into our container hierarchy tree
        view.addSubview(emailTextField)
        view.addSubview(passwordTextField)
        view.addSubview(loginButton)
        view.addSubview(loadingIndicator)
        
        // Wire up the button interaction event path
        loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
    }
    
    private func setupConstraints() {
        // Build crisp Auto Layout constraints using native anchors
        NSLayoutConstraint.activate([
            emailTextField.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emailTextField.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
            emailTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            emailTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            emailTextField.heightAnchor.constraint(equalToConstant: 44),
            
            passwordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 16),
            passwordTextField.leadingAnchor.constraint(equalTo: emailTextField.leadingAnchor),
            passwordTextField.trailingAnchor.constraint(equalTo: emailTextField.trailingAnchor),
            passwordTextField.heightAnchor.constraint(equalToConstant: 44),
            
            loginButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 24),
            loginButton.leadingAnchor.constraint(equalTo: emailTextField.leadingAnchor),
            loginButton.trailingAnchor.constraint(equalTo: emailTextField.trailingAnchor),
            loginButton.heightAnchor.constraint(equalToConstant: 48),
            
            loadingIndicator.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 16),
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    @objc private func loginButtonTapped() {
        // Sync typed user information into our bound View Model state slots
        viewModel.emailInput = emailTextField.text ?? ""
        viewModel.passwordInput = passwordTextField.text ?? ""
        
        Task {
            // Update the UI state spinner representation
            loadingIndicator.startAnimating()
            loginButton.isEnabled = false
            
            // Execute the background network task
            await viewModel.performLogin()
            
            // Tear down running spinner flags and evaluate incoming exceptions
            loadingIndicator.stopAnimating()
            loginButton.isEnabled = true
            
            if let errorMessage = viewModel.errorMessage {
                showErrorPopup(errorMessage)
            } else if viewModel.isAuthenticated {
                loginSuccessHandler?()
            }
        }
    }
    
    private func showErrorPopup(_ message: String) {
        let alert = UIAlertController(title: "Security Alert", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Acknowledge", style: .default))
        present(alert, animated: true)
    }
}
