import SwiftUI

struct BudgetView: View {
    @StateObject private var viewModel = BudgetViewModel()
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    ProgressView()
                } else if viewModel.budgets.isEmpty {
                    EmptyBudgetView(onAddBudget: {
                        viewModel.showingAddBudget = true
                    })
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            // Budget Summary
                            BudgetSummaryCard(
                                budgeted: viewModel.formattedTotalBudgeted,
                                spent: viewModel.formattedTotalSpent
                            )
                            
                            // Budget List
                            VStack(spacing: 12) {
                                ForEach(viewModel.budgets) { budget in
                                    BudgetCard(budget: budget, onDelete: {
                                        Task {
                                            await viewModel.deleteBudget(budget)
                                        }
                                    })
                                }
                            }
                        }
                        .padding(.vertical)
                    }
                }
            }
            .navigationTitle("Budget")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        viewModel.showingAddBudget = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $viewModel.showingAddBudget) {
                AddBudgetView(viewModel: viewModel)
            }
        }
        .task {
            await viewModel.loadBudgets()
        }
    }
}

// MARK: - Budget Summary Card
struct BudgetSummaryCard: View {
    let budgeted: String
    let spent: String
    
    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Budgeted")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(budgeted)
                    .font(.title3)
                    .fontWeight(.semibold)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Spent")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(spent)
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

// MARK: - Budget Card
struct BudgetCard: View {
    let budget: Budget
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(budget.category)
                    .font(.headline)
                
                Spacer()
                
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
            
            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(statusColor(for: budget))
                        .frame(width: geometry.size.width * budget.progress, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Spent: \(budget.formattedSpent)")
                        .font(.subheadline)
                    Text("Budget: \(budget.formattedAmount)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(budget.formattedRemaining) left")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text("\(Int(budget.progress * 100))% used")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(uiColor: .systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 5)
        )
        .padding(.horizontal)
    }
    
    private func statusColor(for budget: Budget) -> Color {
        switch budget.status {
        case .onTrack:
            return .green
        case .warning:
            return .yellow
        case .overBudget:
            return .red
        }
    }
}

// MARK: - Budget Progress Card (for Dashboard)
struct BudgetProgressCard: View {
    let budget: Budget
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(budget.category)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Text("\(Int(budget.progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 6)
                        .cornerRadius(3)
                    
                    Rectangle()
                        .fill(statusColor(for: budget))
                        .frame(width: geometry.size.width * budget.progress, height: 6)
                        .cornerRadius(3)
                }
            }
            .frame(height: 6)
            
            Text("\(budget.formattedSpent) of \(budget.formattedAmount)")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(uiColor: .systemBackground))
        )
        .padding(.horizontal)
    }
    
    private func statusColor(for budget: Budget) -> Color {
        switch budget.status {
        case .onTrack:
            return .green
        case .warning:
            return .yellow
        case .overBudget:
            return .red
        }
    }
}

// MARK: - Add Budget View
struct AddBudgetView: View {
    @ObservedObject var viewModel: BudgetViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var category = ""
    @State private var amount = ""
    @State private var period = "monthly"
    
    let periods = ["weekly", "monthly", "yearly"]
    let categories = ["Food & Dining", "Shopping", "Transportation", "Entertainment", "Bills & Utilities", "Healthcare", "Travel", "Other"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Budget Details") {
                    Picker("Category", selection: $category) {
                        ForEach(categories, id: \.self) { cat in
                            Text(cat).tag(cat)
                        }
                    }
                    
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    Picker("Period", selection: $period) {
                        ForEach(periods, id: \.self) { p in
                            Text(p.capitalized).tag(p)
                        }
                    }
                }
                
                Section {
                    Button("Create Budget") {
                        guard let amountValue = Double(amount), !category.isEmpty else { return }
                        
                        Task {
                            await viewModel.createBudget(
                                category: category,
                                amount: amountValue,
                                period: period
                            )
                            dismiss()
                        }
                    }
                    .disabled(category.isEmpty || amount.isEmpty)
                }
            }
            .navigationTitle("New Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                category = categories.first ?? ""
            }
        }
    }
}

// MARK: - Empty State
struct EmptyBudgetView: View {
    let onAddBudget: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "dollarsign.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("No Budgets Created")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Create budgets to track your spending and reach your financial goals")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: onAddBudget) {
                Label("Create Budget", systemImage: "plus.circle.fill")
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

#Preview {
    BudgetView()
}
