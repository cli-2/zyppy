import Foundation

class APIClient {
    static let shared = APIClient()
    
    // TODO: Update with your actual backend URL
    private let baseURL = "http://localhost:3000/api"
    
    // TODO: Replace with actual user ID (from authentication)
    var currentUserId = "demo-user-id"
    
    private init() {}
    
    // MARK: - Generic Request Method
    private func request<T: Decodable>(
        endpoint: String,
        method: String = "GET",
        body: Data? = nil,
        responseType: T.Type
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let body = body {
            request.httpBody = body
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        do {
            let decodedData = try decoder.decode(T.self, from: data)
            return decodedData
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError
        }
    }
    
    // MARK: - Plaid APIs
    func createLinkToken() async throws -> String {
        struct Request: Codable {
            let userId: String
        }
        
        let requestBody = Request(userId: currentUserId)
        let data = try JSONEncoder().encode(requestBody)
        
        let response: LinkTokenResponse = try await request(
            endpoint: "/plaid/create-link-token",
            method: "POST",
            body: data,
            responseType: LinkTokenResponse.self
        )
        
        return response.linkToken
    }
    
    func exchangePublicToken(publicToken: String) async throws -> ExchangeTokenResponse {
        let requestBody = ExchangeTokenRequest(publicToken: publicToken, userId: currentUserId)
        let data = try JSONEncoder().encode(requestBody)
        
        return try await request(
            endpoint: "/plaid/exchange-public-token",
            method: "POST",
            body: data,
            responseType: ExchangeTokenResponse.self
        )
    }
    
    func syncTransactions() async throws {
        struct SyncResponse: Codable {
            let success: Bool
            let transactionCount: Int
        }
        
        let _: SyncResponse = try await request(
            endpoint: "/plaid/sync/\(currentUserId)",
            method: "POST",
            body: nil,
            responseType: SyncResponse.self
        )
    }
    
    // MARK: - Dashboard API
    func getDashboardData() async throws -> DashboardData {
        return try await request(
            endpoint: "/dashboard/\(currentUserId)",
            method: "GET",
            body: nil,
            responseType: DashboardData.self
        )
    }
    
    // MARK: - Accounts APIs
    func getAccounts() async throws -> [Account] {
        let response: AccountsResponse = try await request(
            endpoint: "/accounts/\(currentUserId)",
            method: "GET",
            body: nil,
            responseType: AccountsResponse.self
        )
        return response.accounts
    }
    
    func getAccount(accountId: String) async throws -> Account {
        struct AccountResponse: Codable {
            let account: Account
        }
        
        let response: AccountResponse = try await request(
            endpoint: "/accounts/detail/\(accountId)",
            method: "GET",
            body: nil,
            responseType: AccountResponse.self
        )
        return response.account
    }
    
    // MARK: - Transactions APIs
    func getTransactions(
        startDate: String? = nil,
        endDate: String? = nil,
        accountId: String? = nil,
        search: String? = nil,
        limit: Int = 100
    ) async throws -> [Transaction] {
        var queryItems: [URLQueryItem] = [URLQueryItem(name: "limit", value: "\(limit)")]
        
        if let startDate = startDate {
            queryItems.append(URLQueryItem(name: "startDate", value: startDate))
        }
        if let endDate = endDate {
            queryItems.append(URLQueryItem(name: "endDate", value: endDate))
        }
        if let accountId = accountId {
            queryItems.append(URLQueryItem(name: "accountId", value: accountId))
        }
        if let search = search {
            queryItems.append(URLQueryItem(name: "search", value: search))
        }
        
        var components = URLComponents(string: "\(baseURL)/transactions/\(currentUserId)")
        components?.queryItems = queryItems
        
        guard let url = components?.url else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        let (data, _) = try await URLSession.shared.data(for: request)
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        let response = try decoder.decode(TransactionsResponse.self, from: data)
        return response.transactions
    }
    
    func getRecentTransactions(limit: Int = 10) async throws -> [Transaction] {
        let response: TransactionsResponse = try await request(
            endpoint: "/transactions/\(currentUserId)/recent?limit=\(limit)",
            method: "GET",
            body: nil,
            responseType: TransactionsResponse.self
        )
        return response.transactions
    }
    
    // MARK: - Budgets APIs
    func getBudgets() async throws -> [Budget] {
        let response: BudgetsResponse = try await request(
            endpoint: "/budgets/\(currentUserId)",
            method: "GET",
            body: nil,
            responseType: BudgetsResponse.self
        )
        return response.budgets
    }
    
    func createBudget(category: String, amount: Double, period: String, startDate: String) async throws -> Budget {
        struct Response: Codable {
            let budget: Budget
        }
        
        let requestBody = BudgetCreateRequest(
            userId: currentUserId,
            category: category,
            amount: amount,
            period: period,
            startDate: startDate
        )
        let data = try JSONEncoder().encode(requestBody)
        
        let response: Response = try await request(
            endpoint: "/budgets",
            method: "POST",
            body: data,
            responseType: Response.self
        )
        return response.budget
    }
    
    func deleteBudget(budgetId: String) async throws {
        struct Request: Codable {
            let userId: String
        }
        struct Response: Codable {
            let success: Bool
        }
        
        let requestBody = Request(userId: currentUserId)
        let data = try JSONEncoder().encode(requestBody)
        
        let _: Response = try await request(
            endpoint: "/budgets/\(budgetId)",
            method: "DELETE",
            body: data,
            responseType: Response.self
        )
    }
}

// MARK: - API Errors
enum APIError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingError
    case noData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        case .decodingError:
            return "Failed to decode response"
        case .noData:
            return "No data received"
        }
    }
}
