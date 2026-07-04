import SwiftUI

/// A form sheet for filing a new insurance claim entry into the local cache.
struct AddClaimView: View {
    
    @ObservedObject var viewModel: ClaimsListViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var type = ""
    @State private var policyNumber = ""
    @State private var status = "In Review"
    @State private var incidentDate = ""
    @State private var adjustorName = ""
    @State private var adjustorEmail = ""
    @State private var estimatedPayout = ""
    @State private var description = ""
    @State private var isSaving = false
    
    private let statusOptions = ["In Review", "Approved", "Closed", "Pending"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Claim Details") {
                    TextField("Claim Type (e.g. Auto Collision)", text: $type)
                    TextField("Policy Number", text: $policyNumber)
                    Picker("Status", selection: $status) {
                        ForEach(statusOptions, id: \.self) { option in
                            Text(option).tag(option)
                        }
                    }
                    TextField("Incident Date (YYYY-MM-DD)", text: $incidentDate)
                    TextField("Estimated Payout", text: $estimatedPayout)
                        .keyboardType(.decimalPad)
                    TextField("Description", text: $description)
                }
                
                Section("Adjustor") {
                    TextField("Adjustor Name", text: $adjustorName)
                    TextField("Adjustor Email", text: $adjustorEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                }
            }
            .navigationTitle("New Claim")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await saveClaim() }
                    }
                    .disabled(isSaving || type.isEmpty || policyNumber.isEmpty)
                }
            }
        }
    }
    
    private func saveClaim() async {
        isSaving = true
        
        let payout = Double(estimatedPayout) ?? 0.0
        let date = incidentDate.isEmpty ? formattedToday : incidentDate
        
        let didSave = await viewModel.addClaim(
            type: type,
            policyNumber: policyNumber,
            status: status,
            incidentDate: date,
            adjustorName: adjustorName.isEmpty ? "Unassigned" : adjustorName,
            adjustorEmail: adjustorEmail.isEmpty ? "pending@claimsdrive.com" : adjustorEmail,
            estimatedPayout: payout,
            description: description.isEmpty ? "No description provided." : description
        )
        
        isSaving = false
        
        if didSave {
            dismiss()
        }
    }
    
    private var formattedToday: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}
