import Foundation
import SwiftUI

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var dashboardData: DashboardData?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private let apiClient = APIClient.shared
    
    func loadDashboardData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            dashboardData = try await apiClient.getDashboardData()
        } catch {
            errorMessage = "Failed to load dashboard data: \(error.localizedDescription)"
            print("Error loading dashboard: \(error)")
        }
        
        isLoading = false
    }
    
    func refresh() async {
        // Sync transactions first
        do {
            try await apiClient.syncTransactions()
        } catch {
            print("Error syncing transactions: \(error)")
        }
        
        // Reload dashboard data
        await loadDashboardData()
    }
}
