import Foundation
import SwiftUI

@MainActor
class BudgetViewModel: ObservableObject {
    @Published var budgets: [Budget] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showingAddBudget = false
    
    private let apiClient = APIClient.shared
    
    var totalBudgeted: Double {
        budgets.reduce(0) { $0 + $1.amount }
    }
    
    var totalSpent: Double {
        budgets.reduce(0) { $0 + $1.spent }
    }
    
    var formattedTotalBudgeted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: totalBudgeted)) ?? "$0.00"
    }
    
    var formattedTotalSpent: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: totalSpent)) ?? "$0.00"
    }
    
    func loadBudgets() async {
        isLoading = true
        errorMessage = nil
        
        do {
            budgets = try await apiClient.getBudgets()
        } catch {
            errorMessage = "Failed to load budgets: \(error.localizedDescription)"
            print("Error loading budgets: \(error)")
        }
        
        isLoading = false
    }
    
    func createBudget(category: String, amount: Double, period: String) async {
        do {
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withFullDate]
            let startDate = formatter.string(from: Date())
            
            let newBudget = try await apiClient.createBudget(
                category: category,
                amount: amount,
                period: period,
                startDate: startDate
            )
            budgets.append(newBudget)
        } catch {
            errorMessage = "Failed to create budget: \(error.localizedDescription)"
            print("Error creating budget: \(error)")
        }
    }
    
    func deleteBudget(_ budget: Budget) async {
        do {
            try await apiClient.deleteBudget(budgetId: budget.id)
            budgets.removeAll { $0.id == budget.id }
        } catch {
            errorMessage = "Failed to delete budget: \(error.localizedDescription)"
            print("Error deleting budget: \(error)")
        }
    }
    
    func refresh() async {
        await loadBudgets()
    }
}
