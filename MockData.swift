import SwiftUI

// MARK: - Mock Data for Testing

struct MockData {
    // Mock User
    static let userId = "test-user-123"
    
    // Mock Accounts
    static let accounts: [Account] = [
        Account(
            id: "acc-1",
            plaidItemId: "item-1",
            accountId: "plaid-acc-1",
            name: "Chase Checking",
            officialName: "Chase Total Checking",
            type: "depository",
            subtype: "checking",
            balanceCurrent: 5420.50,
            balanceAvailable: 5420.50,
            currency: "USD",
            institutionName: "Chase",
            institutionId: "ins_3"
        ),
        Account(
            id: "acc-2",
            plaidItemId: "item-1",
            accountId: "plaid-acc-2",
            name: "Chase Savings",
            officialName: "Chase Savings Account",
            type: "depository",
            subtype: "savings",
            balanceCurrent: 12500.75,
            balanceAvailable: 12500.75,
            currency: "USD",
            institutionName: "Chase",
            institutionId: "ins_3"
        ),
        Account(
            id: "acc-3",
            plaidItemId: "item-2",
            accountId: "plaid-acc-3",
            name: "Amex Gold",
            officialName: "American Express Gold Card",
            type: "credit",
            subtype: "credit card",
            balanceCurrent: -1240.30,
            balanceAvailable: 8759.70,
            currency: "USD",
            institutionName: "American Express",
            institutionId: "ins_2"
        )
    ]
    
    // Mock Transactions
    static let transactions: [Transaction] = [
        Transaction(
            id: "trans-1",
            accountId: "acc-1",
            transactionId: "plaid-trans-1",
            date: Date().addingTimeInterval(-86400),
            amount: 45.50,
            name: "Starbucks",
            merchantName: "Starbucks Coffee",
            category: ["Food and Drink", "Restaurants", "Coffee Shop"],
            pending: false,
            accountName: "Chase Checking"
        ),
        Transaction(
            id: "trans-2",
            accountId: "acc-1",
            transactionId: "plaid-trans-2",
            date: Date().addingTimeInterval(-172800),
            amount: 125.00,
            name: "Whole Foods",
            merchantName: "Whole Foods Market",
            category: ["Shops", "Food and Beverage Store", "Supermarkets and Groceries"],
            pending: false,
            accountName: "Chase Checking"
        ),
        Transaction(
            id: "trans-3",
            accountId: "acc-3",
            transactionId: "plaid-trans-3",
            date: Date().addingTimeInterval(-259200),
            amount: 89.99,
            name: "Amazon",
            merchantName: "Amazon.com",
            category: ["Shops", "Digital Purchase"],
            pending: false,
            accountName: "Amex Gold"
        ),
        Transaction(
            id: "trans-4",
            accountId: "acc-1",
            transactionId: "plaid-trans-4",
            date: Date().addingTimeInterval(-345600),
            amount: 65.00,
            name: "Shell Gas Station",
            merchantName: "Shell",
            category: ["Transportation", "Gas Stations"],
            pending: false,
            accountName: "Chase Checking"
        ),
        Transaction(
            id: "trans-5",
            accountId: "acc-2",
            transactionId: "plaid-trans-5",
            date: Date().addingTimeInterval(-432000),
            amount: -2500.00,
            name: "Paycheck Deposit",
            merchantName: nil,
            category: ["Transfer", "Deposit"],
            pending: false,
            accountName: "Chase Savings"
        )
    ]
    
    // Mock Budgets
    static let budgets: [Budget] = [
        Budget(
            id: "budget-1",
            category: "Food & Dining",
            amount: 500.00,
            spent: 320.50,
            period: "monthly",
            startDate: Date()
        ),
        Budget(
            id: "budget-2",
            category: "Transportation",
            amount: 200.00,
            spent: 165.00,
            period: "monthly",
            startDate: Date()
        ),
        Budget(
            id: "budget-3",
            category: "Shopping",
            amount: 300.00,
            spent: 289.99,
            period: "monthly",
            startDate: Date()
        ),
        Budget(
            id: "budget-4",
            category: "Entertainment",
            amount: 150.00,
            spent: 45.00,
            period: "monthly",
            startDate: Date()
        )
    ]
    
    // Mock Dashboard Data
    static let dashboardData = DashboardData(
        totalBalance: 16680.95,
        accounts: 3,
        income: 2500.00,
        expenses: 820.49,
        recentTransactions: Array(transactions.prefix(5)),
        spendingByCategory: [
            CategorySpending(category: "Food & Dining", totalAmount: 320.50, transactionCount: 8),
            CategorySpending(category: "Transportation", totalAmount: 165.00, transactionCount: 5),
            CategorySpending(category: "Shopping", totalAmount: 289.99, transactionCount: 3),
            CategorySpending(category: "Entertainment", totalAmount: 45.00, transactionCount: 2)
        ],
        budgets: budgets
    )
}

// MARK: - Mock API Client for Testing
class MockAPIClient {
    static let shared = MockAPIClient()
    
    private init() {}
    
    func getDashboardData() async throws -> DashboardData {
        try await Task.sleep(nanoseconds: 500_000_000) // Simulate network delay
        return MockData.dashboardData
    }
    
    func getAccounts() async throws -> [Account] {
        try await Task.sleep(nanoseconds: 500_000_000)
        return MockData.accounts
    }
    
    func getTransactions() async throws -> [Transaction] {
        try await Task.sleep(nanoseconds: 500_000_000)
        return MockData.transactions
    }
    
    func getBudgets() async throws -> [Budget] {
        try await Task.sleep(nanoseconds: 500_000_000)
        return MockData.budgets
    }
}
