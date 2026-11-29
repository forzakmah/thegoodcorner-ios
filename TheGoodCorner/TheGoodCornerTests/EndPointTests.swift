//
//  EndPointTests.swift
//  TheGoodCornerTests
//

import XCTest
@testable import TheGoodCorner

final class EndPointTests: XCTestCase {

    func testCategoriesURL() {
        let url = EndPoint.API.categories.endpoint.url()

        XCTAssertEqual(url?.absoluteString, "http://localhost:8080/categories")
        XCTAssertNil(url?.query)
    }

    func testListingsWithPaginationAndQuery() throws {
        let endpoint = EndPoint.API.listings(pagination: .init(page: 2, limit: 20), query: "vélo rouge&co").endpoint
        let url = try XCTUnwrap(endpoint.url())

        XCTAssertEqual(url.path, "/listings")
        XCTAssertEqual(queryItems(of: url), ["page": "2", "limit": "20", "query": "vélo rouge&co"])
        // `&` inside the search term must be escaped so it isn't read as a new parameter.
        XCTAssertTrue(url.absoluteString.contains("query=v%C3%A9lo%20rouge%26co"))
    }

    func testListingsWithoutParametersHasNoQuery() {
        XCTAssertNil(EndPoint.API.listings().endpoint.url()?.query)
    }

    func testEmptyOrNilQueryIsOmitted() {
        let pagination = EndPoint.Pagination(page: 1, limit: 10)

        for query in [nil, ""] as [String?] {
            let url = EndPoint.API.listings(pagination: pagination, query: query).endpoint.url()
            XCTAssertEqual(queryItems(of: url), ["page": "1", "limit": "10"], "query: \(String(describing: query))")
        }
    }

    func testQueryWithoutPaginationOmitsPageAndLimit() {
        let url = EndPoint.API.listings(query: "velo").endpoint.url()

        XCTAssertEqual(queryItems(of: url), ["query": "velo"])
    }

    func testGetRequestSendsAcceptButNoContentType() {
        let endpoint = EndPoint.API.categories.endpoint

        XCTAssertEqual(endpoint.httpMethod, .get)
        XCTAssertEqual(endpoint.headers["Accept"], "application/json")
        XCTAssertNil(endpoint.headers["Content-Type"])
    }

    func testRequestWithBodySendsContentType() {
        let endpoint = EndPoint(path: "/listings", httpMethod: .post, body: Data("{}".utf8))

        XCTAssertEqual(endpoint.headers["Content-Type"], "application/json")
    }

    func testCustomHeaderOverridesDefault() {
        let endpoint = EndPoint(path: "/listings", headers: ["Accept": "text/plain", "X-Trace": "1"])

        XCTAssertEqual(endpoint.headers["Accept"], "text/plain")
        XCTAssertEqual(endpoint.headers["X-Trace"], "1")
    }
}
