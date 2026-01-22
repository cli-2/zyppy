import Foundation

// MARK: - Transaction
struct Transaction: Identifiable, Codable {
    let id: String
    let accountId: String
    let transactionId: String
    let date: Date
    let amount: Double
    let name: String
    let merchantName: String?
    let category: [String]?
    let pending: Bool
    let accountName: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case accountId = "account_id"
        case transactionId = "transaction_id"
        case date
        case amount
        case name
        case merchantName = "merchant_name"
        case category
        case pending
        case accountName = "account_name"
    }
    
    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "USD"
        let value = abs(amount)
        return formatter.string(from: NSNumber(value: value)) ?? "$0.00"
    }
    
    var isExpense: Bool {
        return amount > 0
    }
    
    var primaryCategory: String {
        return category?.first ?? "Other"
    }
    
    var categoryIcon: String {
        guard let category = category?.first?.lowercased() else {
            return "tag.fill"
        }
        
        switch category {
        case _ where category.contains("food"), _ where category.contains("restaurant"):
            return "fork.knife"
        case _ where category.contains("shop"), _ where category.contains("retail"):
            return "bag.fill"
        case _ where category.contains("transfer"):
            return "arrow.left.arrow.right"
        case _ where category.contains("travel"):
            return "airplane"
        case _ where category.contains("gas"), _ where category.contains("automotive"):
            return "car.fill"
        case _ where category.contains("entertainment"):
            return "tv.fill"
        case _ where category.contains("health"):
            return "heart.fill"
        default:
            return "tag.fill"
        }
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// MARK: - Transactions Response
struct TransactionsResponse: Codable {
    let transactions: [Transaction]
    let count: Int
}
