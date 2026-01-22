import Foundation

// MARK: - Dashboard Data
struct DashboardData: Codable {
    let totalBalance: Double
    let accounts: Int
    let income: Double
    let expenses: Double
    let recentTransactions: [Transaction]
    let spendingByCategory: [CategorySpending]
    let budgets: [Budget]
    
    enum CodingKeys: String, CodingKey {
        case totalBalance = "totalBalance"
        case accounts
        case income
        case expenses
        case recentTransactions = "recentTransactions"
        case spendingByCategory = "spendingByCategory"
        case budgets
    }
    
    var formattedTotalBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: totalBalance)) ?? "$0.00"
    }
    
    var formattedIncome: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: income)) ?? "$0.00"
    }
    
    var formattedExpenses: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: expenses)) ?? "$0.00"
    }
    
    var netIncome: Double {
        return income - expenses
    }
    
    var formattedNetIncome: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: netIncome)) ?? "$0.00"
    }
}

// MARK: - Category Spending
struct CategorySpending: Codable, Identifiable {
    let category: String
    let totalAmount: Double
    let transactionCount: Int
    
    var id: String { category }
    
    enum CodingKeys: String, CodingKey {
        case category
        case totalAmount = "total_amount"
        case transactionCount = "transaction_count"
    }
    
    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: totalAmount)) ?? "$0.00"
    }
}
