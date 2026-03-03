import Foundation

actor CalAPIClient {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let authService: AuthenticationService

    init(authService: AuthenticationService) {
        self.authService = authService

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = Constants.Defaults.requestTimeoutInterval
        config.timeoutIntervalForResource = Constants.Defaults.resourceTimeoutInterval
        self.session = URLSession(configuration: config)

        self.decoder = JSONDecoder()
    }

    func request<T: Decodable>(_ endpoint: CalAPIEndpoint) async throws -> T {
        let baseURL = await authService.baseURL
        let apiKey = await authService.apiKey

        guard let baseURL, let apiKey, !baseURL.isEmpty, !apiKey.isEmpty else {
            throw CalAPIError.notConfigured
        }

        // Build URL
        var urlComponents = URLComponents(string: baseURL + endpoint.path)
        urlComponents?.queryItems = endpoint.queryItems

        guard let url = urlComponents?.url else {
            throw CalAPIError.invalidURL
        }

        // Build request
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue(endpoint.apiVersion, forHTTPHeaderField: "cal-api-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body = try endpoint.body() {
            request.httpBody = body
        }

        // Execute
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw CalAPIError.networkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw CalAPIError.invalidResponse
        }

        // Handle non-success status codes
        guard (200...299).contains(httpResponse.statusCode) else {
            let errorBody = try? decoder.decode(APIResponse<EmptyResponse>.self, from: data)
            throw CalAPIError.httpError(
                statusCode: httpResponse.statusCode,
                message: errorBody?.error?.message ?? String(data: data, encoding: .utf8)
            )
        }

        // Decode response
        do {
            let apiResponse = try decoder.decode(APIResponse<T>.self, from: data)
            if apiResponse.status == "error" {
                throw CalAPIError.apiError(
                    code: apiResponse.error?.code,
                    message: apiResponse.error?.message
                )
            }
            guard let responseData = apiResponse.data else {
                throw CalAPIError.invalidResponse
            }
            return responseData
        } catch let error as CalAPIError {
            throw error
        } catch {
            throw CalAPIError.decodingError(error.localizedDescription)
        }
    }

    func requestVoid(_ endpoint: CalAPIEndpoint) async throws {
        let _: EmptyResponse = try await request(endpoint)
    }
}
