import Foundation

// MARK: - Account
struct Account: Identifiable, Codable {
    let id: String
    let plaidItemId: String?
    let accountId: String
    let name: String
    let officialName: String?
    let type: String
    let subtype: String?
    let balanceCurrent: Double
    let balanceAvailable: Double?
    let currency: String
    let institutionName: String?
    let institutionId: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case plaidItemId = "plaid_item_id"
        case accountId = "account_id"
        case name
        case officialName = "official_name"
        case type
        case subtype
        case balanceCurrent = "balance_current"
        case balanceAvailable = "balance_available"
        case currency
        case institutionName = "institution_name"
        case institutionId = "institution_id"
    }
    
    var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.string(from: NSNumber(value: balanceCurrent)) ?? "$0.00"
    }
    
    var accountTypeIcon: String {
        switch type.lowercased() {
        case "depository":
            return subtype?.lowercased() == "checking" ? "building.columns.fill" : "banknote.fill"
        case "credit":
            return "creditcard.fill"
        case "investment":
            return "chart.line.uptrend.xyaxis"
        default:
            return "dollarsign.circle.fill"
        }
    }
}

// MARK: - Accounts Response
struct AccountsResponse: Codable {
    let accounts: [Account]
    let groupedAccounts: [String: [Account]]?
    
    enum CodingKeys: String, CodingKey {
        case accounts
        case groupedAccounts = "groupedAccounts"
    }
}
