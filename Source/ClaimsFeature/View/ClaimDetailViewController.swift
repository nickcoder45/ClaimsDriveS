import UIKit
import DataKit

/// A programmatic, storyboardless UIKit view controller designed to display detailed claim data.
/// Presented as a native sheet modal to satisfy the multi-framework hybrid presentation requirement.
@MainActor
public final class ClaimDetailViewController: UIViewController {
    
    private let claim: ClaimDTO
    
    // UI Layout components declared programmatically with explicit anchor support
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .systemOrange
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descriptionTextView: UITextView = {
        let textView = UITextView()
        textView.font = .systemFont(ofSize: 16)
        textView.isEditable = false
        textView.textColor = .secondaryLabel
        textView.backgroundColor = .clear
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    private let adjustorCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemGroupedBackground
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let adjustorTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "ASSIGNED INSURANCE ADJUSTOR"
        label.font = .systemFont(ofSize: 12, weight: .black)
        label.textColor = .tertiaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let adjustorNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .label
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let adjustorEmailLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.textColor = .link
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let closeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Dismiss Summary", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = .systemGray6
        button.setTitleColor(.label, for: .normal)
        button.layer.cornerRadius = 10
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    /// Initializes the detailed popup interface configuration with a target claim snapshot record.
    public init(claim: ClaimDTO) {
        self.claim = claim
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
        populateData()
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        // Assemble subview stack layout structures
        view.addSubview(titleLabel)
        view.addSubview(statusLabel)
        view.addSubview(descriptionTextView)
        
        view.addSubview(adjustorCardView)
        adjustorCardView.addSubview(adjustorTitleLabel)
        adjustorCardView.addSubview(adjustorNameLabel)
        adjustorCardView.addSubview(adjustorEmailLabel)
        
        view.addSubview(closeButton)
        
        closeButton.addTarget(self, action: #selector(closeButtonTapped), for: .touchUpInside)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            statusLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            statusLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            
            descriptionTextView.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: 20),
            descriptionTextView.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descriptionTextView.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 120),
            
            adjustorCardView.topAnchor.constraint(equalTo: descriptionTextView.bottomAnchor, constant: 24),
            adjustorCardView.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            adjustorCardView.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            adjustorCardView.heightAnchor.constraint(equalToConstant: 100),
            
            adjustorTitleLabel.topAnchor.constraint(equalTo: adjustorCardView.topAnchor, constant: 14),
            adjustorTitleLabel.leadingAnchor.constraint(equalTo: adjustorCardView.leadingAnchor, constant: 16),
            
            adjustorNameLabel.topAnchor.constraint(equalTo: adjustorTitleLabel.bottomAnchor, constant: 8),
            adjustorNameLabel.leadingAnchor.constraint(equalTo: adjustorTitleLabel.leadingAnchor),
            
            adjustorEmailLabel.topAnchor.constraint(equalTo: adjustorNameLabel.bottomAnchor, constant: 4),
            adjustorEmailLabel.leadingAnchor.constraint(equalTo: adjustorTitleLabel.leadingAnchor),
            
            closeButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            closeButton.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            closeButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            closeButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func populateData() {
        titleLabel.text = claim.type
        statusLabel.text = "Status: \(claim.status.uppercased())"
        descriptionTextView.text = claim.description
        adjustorNameLabel.text = claim.adjustorName
        adjustorEmailLabel.text = claim.adjustorEmail
        
        // Dynamically style the status label color based on processing parameters
        switch claim.status.lowercased() {
        case "approved", "resolved":
            statusLabel.textColor = .systemGreen
        case "in review", "pending":
            statusLabel.textColor = .systemOrange
        default:
            statusLabel.textColor = .systemRed
        }
    }
    
    @objc private func closeButtonTapped() {
        dismiss(animated: true, completion: nil)
    }
}
