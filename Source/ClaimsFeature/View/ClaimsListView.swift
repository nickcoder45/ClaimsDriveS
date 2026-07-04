import SwiftUI
import DataKit

/// An enterprise-grade, data-driven SwiftUI Claims Dashboard View.
/// Leverages native pull-to-refresh structures and performance list layouts.
public struct ClaimsListView: View {
    
    @ObservedObject private var viewModel: ClaimsListViewModel
    private var onLogoutTriggered: () -> Void
    private var onClaimSelected: (ClaimDTO) -> Void
    
    @State private var isPresentingAddClaim = false
    
    public init(
        viewModel: ClaimsListViewModel,
        onClaimSelected: @escaping (ClaimDTO) -> Void,
        onLogoutTriggered: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.onClaimSelected = onClaimSelected
        self.onLogoutTriggered = onLogoutTriggered
    }
    
    public var body: some View {
        NavigationView {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack {
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.9))
                            .cornerRadius(8)
                            .padding(.top, 8)
                            .transition(.move(edge: .top))
                    }
                    
                    if viewModel.claims.isEmpty && viewModel.isLoading {
                        ProgressView("Retrieving Secure Profiles...")
                            .padding()
                        Spacer()
                    } else if viewModel.claims.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "folder.badge.questionmark")
                                .font(.system(size: 48))
                                .foregroundColor(.secondary)
                            Text("No Claims File Found")
                                .font(.headline)
                            Text("Tap + to file a new claim, or pull down to sync.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(40)
                        Spacer()
                    } else {
                        List {
                            ForEach(viewModel.claims, id: \.claimId) { claim in
                                Button(action: { onClaimSelected(claim) }) {
                                    ClaimRowView(claim: claim)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            .onDelete { offsets in
                                Task { await viewModel.deleteClaims(at: offsets) }
                            }
                        }
                        .listStyle(InsetGroupedListStyle())
                        .refreshable {
                            await viewModel.refreshClaimsFromServer()
                        }
                    }
                }
            }
            .navigationTitle("Claims Tracker")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { isPresentingAddClaim = true }) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add Claim")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: onLogoutTriggered) {
                        Text("Logout")
                            .fontWeight(.semibold)
                            .foregroundColor(.red)
                    }
                }
            }
            .sheet(isPresented: $isPresentingAddClaim) {
                AddClaimView(viewModel: viewModel)
            }
        }
        .task {
            await viewModel.loadClaims()
        }
    }
}

/// A decoupled cell view handling claim metric display parameters.
struct ClaimRowView: View {
    let claim: ClaimDTO
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(claim.type)
                    .font(.headline)
                Text("Policy: \(claim.policyNumber)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("Filed: \(claim.incidentDate)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 6) {
                Text(String(format: "$%.2f", claim.estimatedPayout))
                    .font(.subheadline)
                    .fontWeight(.bold)
                
                Text(claim.status)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor(claim.status).opacity(0.15))
                    .foregroundColor(statusColor(claim.status))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
    
    private func statusColor(_ status: String) -> Color {
        switch status.lowercased() {
        case "approved", "resolved", "closed": return .green
        case "in review", "pending": return .orange
        default: return .red
        }
    }
}
