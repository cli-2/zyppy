import Foundation

// MARK: - Plaid Link Token Response
struct LinkTokenResponse: Codable {
    let linkToken: String
    
    enum CodingKeys: String, CodingKey {
        case linkToken = "link_token"
    }
}

// MARK: - Plaid Exchange Token Request
struct ExchangeTokenRequest: Codable {
    let publicToken: String
    let userId: String
}

// MARK: - Plaid Exchange Token Response
struct ExchangeTokenResponse: Codable {
    let success: Bool
    let accounts: [Account]
    let transactionCount: Int
    
    enum CodingKeys: String, CodingKey {
        case success
        case accounts
        case transactionCount = "transactionCount"
    }
}
