import SwiftUI

struct AtAGlanceView: View {
    @StateObject private var viewModel = DashboardViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                if viewModel.isLoading {
                    ProgressView()
                        .padding()
                } else if let data = viewModel.dashboardData {
                    VStack(spacing: 20) {
                        // Total Balance Card
                        TotalBalanceCard(balance: data.formattedTotalBalance)
                        
                        // Income vs Expenses
                        IncomeExpenseCard(
                            income: data.formattedIncome,
                            expenses: data.formattedExpenses,
                            net: data.formattedNetIncome
                        )
                        
                        // Spending by Category
                        if !data.spendingByCategory.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Spending This Month")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(data.spendingByCategory) { spending in
                                    CategorySpendingRow(spending: spending)
                                }
                            }
                        }
                        
                        // Recent Transactions
                        if !data.recentTransactions.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Recent Transactions")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(data.recentTransactions.prefix(5)) { transaction in
                                    TransactionRow(transaction: transaction)
                                }
                            }
                        }
                        
                        // Budget Overview
                        if !data.budgets.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Budget Status")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(data.budgets.prefix(3)) { budget in
                                    BudgetProgressCard(budget: budget)
                                }
                            }
                        }
                    }
                    .padding(.vertical)
                } else if let error = viewModel.errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                        Text(error)
                            .multilineTextAlignment(.center)
                        Button("Retry") {
                            Task {
                                await viewModel.loadDashboardData()
                            }
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                } else {
                    VStack(spacing: 16) {
                        Image(systemName: "chart.pie")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("No data available")
                            .font(.headline)
                        Text("Link your bank accounts to get started")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }
            }
            .navigationTitle("At a Glance")
            .refreshable {
                await viewModel.refresh()
            }
        }
        .task {
            await viewModel.loadDashboardData()
        }
    }
}

// MARK: - Supporting Views

struct TotalBalanceCard: View {
    let balance: String
    
    var body: some View {
        VStack(spacing: 8) {
            Text("Total Balance")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text(balance)
                .font(.system(size: 36, weight: .bold))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(uiColor: .systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 10)
        )
        .padding(.horizontal)
    }
}

struct IncomeExpenseCard: View {
    let income: String
    let expenses: String
    let net: String
    
    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading) {
                Text("Income")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(income)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
            
            Divider()
            
            VStack(alignment: .leading) {
                Text("Expenses")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(expenses)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(uiColor: .systemBackground))
                .shadow(color: .black.opacity(0.1), radius: 10)
        )
        .padding(.horizontal)
    }
}

struct CategorySpendingRow: View {
    let spending: CategorySpending
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(spending.category)
                    .font(.subheadline)
                Text("\(spending.transactionCount) transactions")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text(spending.formattedAmount)
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

#Preview {
    AtAGlanceView()
}
