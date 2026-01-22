import Foundation
import SwiftUI

@MainActor
class AccountsViewModel: ObservableObject {
    @Published var accounts: [Account] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showingLinkAccount = false
    
    private let apiClient = APIClient.shared
    
    var groupedAccounts: [String: [Account]] {
        Dictionary(grouping: accounts) { account in
            account.institutionName ?? "Unknown Bank"
        }
    }
    
    var totalBalance: Double {
        accounts.reduce(0) { $0 + $1.balanceCurrent }
    }
    
    var formattedTotalBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: totalBalance)) ?? "$0.00"
    }
    
    func loadAccounts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            accounts = try await apiClient.getAccounts()
        } catch {
            errorMessage = "Failed to load accounts: \(error.localizedDescription)"
            print("Error loading accounts: \(error)")
        }
        
        isLoading = false
    }
    
    func refresh() async {
        await loadAccounts()
    }
}
