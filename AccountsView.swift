import SwiftUI

struct AccountsView: View {
    @StateObject private var viewModel = AccountsViewModel()
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.accounts.isEmpty {
                    EmptyAccountsView(onLinkAccount: {
                        viewModel.showingLinkAccount = true
                    })
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Total Balance Summary
                            VStack(spacing: 8) {
                                Text("Total Balance")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Text(viewModel.formattedTotalBalance)
                                    .font(.system(size: 32, weight: .bold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(uiColor: .systemBackground))
                                    .shadow(color: .black.opacity(0.1), radius: 10)
                            )
                            .padding(.horizontal)
                            
                            // Accounts grouped by institution
                            ForEach(Array(viewModel.groupedAccounts.keys.sorted()), id: \.self) { institution in
                                if let accounts = viewModel.groupedAccounts[institution] {
                                    VStack(alignment: .leading, spacing: 12) {
                                        Text(institution)
                                            .font(.headline)
                                            .padding(.horizontal)
                                        
                                        ForEach(accounts) { account in
                                            AccountCard(account: account)
                                        }
                                    }
                                }
                            }
                            
                            // Link Account Button
                            Button(action: {
                                viewModel.showingLinkAccount = true
                            }) {
                                Label("Link Another Account", systemImage: "plus.circle.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .foregroundColor(.white)
                                    .cornerRadius(12)
                            }
                            .padding(.horizontal)
                            .padding(.top)
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Accounts")
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $viewModel.showingLinkAccount) {
                PlaidLinkView(onSuccess: {
                    Task {
                        await viewModel.loadAccounts()
                    }
                })
            }
        }
        .task {
            await viewModel.loadAccounts()
        }
    }
}

// MARK: - Account Card
struct AccountCard: View {
    let account: Account
    
    var body: some View {
        HStack(spacing: 16) {
            // Account Icon
            Image(systemName: account.accountTypeIcon)
                .font(.title2)
                .foregroundColor(.blue)
                .frame(width: 40, height: 40)
                .background(Color.blue.opacity(0.1))
                .clipShape(Circle())
            
            // Account Info
            VStack(alignment: .leading, spacing: 4) {
                Text(account.name)
                    .font(.headline)
                Text(account.type.capitalized)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Balance
            Text(account.formattedBalance)
                .font(.headline)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(uiColor: .systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 5)
        )
        .padding(.horizontal)
    }
}

// MARK: - Empty State
struct EmptyAccountsView: View {
    let onLinkAccount: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "building.columns")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Accounts Linked")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Connect your bank accounts to start tracking your finances")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: onLinkAccount) {
                Label("Link Account", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding()
                    .frame(maxWidth: 250)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            .padding(.top)
        }
    }
}

// MARK: - Plaid Link View (Placeholder)
struct PlaidLinkView: View {
    let onSuccess: () -> Void
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "link")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("Plaid Link Integration")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("To complete this integration, you need to:\n\n1. Add Plaid Link iOS SDK via SPM\n2. Import LinkKit framework\n3. Implement link handler\n\nPackage URL:\nhttps://github.com/plaid/plaid-link-ios")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 30)
                
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
            .navigationTitle("Link Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AccountsView()
}
