//
//  EndPoint.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//
import Foundation

nonisolated struct EndPoint: Sendable {
    private static let defaultBaseURL = APIConfig.baseURL.absoluteString

    private static let contentTypeKey = "Content-Type"
    private static let acceptKey = "Accept"
    private static let applicationJsonValue = "application/json"

    let baseURL: String
    let path: String
    let httpMethod: HTTPMethod
    let queryItems: [URLQueryItem]
    let headers: [String: String]
    let body: Data?

    init(
        baseURL: String = EndPoint.defaultBaseURL,
        path: String,
        httpMethod: HTTPMethod = .get,
        queryItems: [URLQueryItem] = [],
        headers: [String: String] = [:],
        body: Data? = nil
    ) {
        self.baseURL = baseURL
        self.path = path
        self.httpMethod = httpMethod
        self.queryItems = queryItems
        self.body = body

        var allHeaders = [Self.acceptKey: Self.applicationJsonValue]
        // content type only when request has a body
        if body != nil {
            allHeaders[Self.contentTypeKey] = Self.applicationJsonValue
        }
        // merge all headers
        self.headers = allHeaders.merging(headers) { _, custom in custom }
    }

    func url() -> URL? {
        guard var components = URLComponents(string: baseURL) else { return nil }
        components.path += path
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        return components.url
    }
}

extension EndPoint {
    nonisolated struct Pagination: Sendable, Equatable {
        let page: Int
        let limit: Int
    }

    nonisolated enum API: Sendable {
        case listings(pagination: Pagination? = nil, query: String? = nil)
        case categories

        var endpoint: EndPoint {
            switch self {
            case let .listings(pagination, query):
                var items: [URLQueryItem] = []
                if let pagination {
                    items.append(URLQueryItem(name: "page", value: String(pagination.page)))
                    items.append(URLQueryItem(name: "limit", value: String(pagination.limit)))
                }
                if let query, !query.isEmpty {
                    items.append(URLQueryItem(name: "query", value: query))
                }
                return EndPoint(path: "/listings", queryItems: items)

            case .categories:
                return EndPoint(path: "/categories")
            }
        }
    }
}
