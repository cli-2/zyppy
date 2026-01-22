import Foundation

// MARK: - Budget
struct Budget: Identifiable, Codable {
    let id: String
    let category: String
    let amount: Double
    let spent: Double
    let period: String
    let startDate: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case category
        case amount
        case spent
        case period
        case startDate = "start_date"
    }
    
    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? "$0.00"
    }
    
    var formattedSpent: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: spent)) ?? "$0.00"
    }
    
    var progress: Double {
        guard amount > 0 else { return 0 }
        return min(spent / amount, 1.0)
    }
    
    var remaining: Double {
        return max(amount - spent, 0)
    }
    
    var formattedRemaining: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        return formatter.string(from: NSNumber(value: remaining)) ?? "$0.00"
    }
    
    var status: BudgetStatus {
        let percentage = (spent / amount) * 100
        if percentage >= 100 {
            return .overBudget
        } else if percentage >= 80 {
            return .warning
        } else {
            return .onTrack
        }
    }
    
    var statusColor: String {
        switch status {
        case .onTrack:
            return "green"
        case .warning:
            return "yellow"
        case .overBudget:
            return "red"
        }
    }
}

enum BudgetStatus {
    case onTrack
    case warning
    case overBudget
}

// MARK: - Budget Response
struct BudgetsResponse: Codable {
    let budgets: [Budget]
}

// MARK: - Budget Create Request
struct BudgetCreateRequest: Codable {
    let userId: String
    let category: String
    let amount: Double
    let period: String
    let startDate: String
}
