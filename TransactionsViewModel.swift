import Foundation
import SwiftUI

@MainActor
class TransactionsViewModel: ObservableObject {
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var selectedAccount: Account?
    @Published var startDate: Date?
    @Published var endDate: Date?
    
    private let apiClient = APIClient.shared
    
    var filteredTransactions: [Transaction] {
        transactions.filter { transaction in
            let matchesSearch = searchText.isEmpty ||
                transaction.name.localizedCaseInsensitiveContains(searchText) ||
                (transaction.merchantName?.localizedCaseInsensitiveContains(searchText) ?? false)
            
            let matchesAccount = selectedAccount == nil || transaction.accountId == selectedAccount?.id
            
            return matchesSearch && matchesAccount
        }
    }
    
    func loadTransactions() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let dateFormatter = ISO8601DateFormatter()
            dateFormatter.formatOptions = [.withFullDate]
            
            let startDateStr = startDate.map { dateFormatter.string(from: $0) }
            let endDateStr = endDate.map { dateFormatter.string(from: $0) }
            
            transactions = try await apiClient.getTransactions(
                startDate: startDateStr,
                endDate: endDateStr,
                accountId: selectedAccount?.id,
                search: searchText.isEmpty ? nil : searchText,
                limit: 200
            )
        } catch {
            errorMessage = "Failed to load transactions: \(error.localizedDescription)"
            print("Error loading transactions: \(error)")
        }
        
        isLoading = false
    }
    
    func refresh() async {
        await loadTransactions()
    }
    
    func clearFilters() {
        searchText = ""
        selectedAccount = nil
        startDate = nil
        endDate = nil
    }
}
