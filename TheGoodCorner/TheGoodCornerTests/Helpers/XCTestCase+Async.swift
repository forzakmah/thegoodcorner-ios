//
//  XCTestCase+Async.swift
//  TheGoodCornerTests
//

import XCTest

extension XCTestCase {
    /// Asserts that `body` throws exactly `expected`.
    func assertThrows<E: Error & Equatable, T>(_ expected: E, _ body: () async throws -> T) async {
        do {
            _ = try await body()
            XCTFail("Expected \(expected) to be thrown")
        } catch {
            XCTAssertEqual(error as? E, expected)
        }
    }

    /// Query items of a URL as a dictionary, so assertions don't depend on parameter order.
    func queryItems(of url: URL?) -> [String: String] {
        guard let url, let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: items.map { ($0.name, $0.value ?? "") })
    }
}
