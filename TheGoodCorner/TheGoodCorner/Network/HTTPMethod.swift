//
//  HTTPMethod.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

nonisolated enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}
