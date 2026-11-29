//
//  MockNetworkClient.swift
//  TheGoodCornerTests
//

import Foundation
@testable import TheGoodCorner

/// Stub `NetworkClient` that returns canned JSON (decoded with the real `JSONDecoder.api`)
/// or a canned error, and records every endpoint it receives.
final class MockNetworkClient: NetworkClient, @unchecked Sendable {
    private let lock = NSLock()
    private var _receivedEndpoints: [EndPoint] = []
    private let result: Result<Data, Error>

    init(result: Result<Data, Error>) {
        self.result = result
    }

    var receivedEndpoints: [EndPoint] {
        lock.withLock { _receivedEndpoints }
    }

    func request<T: Decodable & Sendable>(_ endpoint: EndPoint) async throws -> T {
        lock.withLock { _receivedEndpoints.append(endpoint) }
        let data = try result.get()
        return try JSONDecoder.api.decode(T.self, from: data)
    }
}
