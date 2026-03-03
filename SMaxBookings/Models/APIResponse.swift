import Foundation

struct APIResponse<T: Decodable>: Decodable {
    let status: String
    let data: T?
    let error: APIErrorDetail?
}

struct APIErrorDetail: Decodable {
    let code: String?
    let message: String?
}

struct EmptyResponse: Decodable {}
