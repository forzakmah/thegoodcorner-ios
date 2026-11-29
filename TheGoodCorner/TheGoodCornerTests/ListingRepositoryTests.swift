//
//  ListingRepositoryTests.swift
//  TheGoodCornerTests
//

import XCTest
@testable import TheGoodCorner

@MainActor
final class ListingRepositoryTests: XCTestCase {

    func testSendsListingsEndpointWithPageLimitAndQuery() async throws {
        let client = MockNetworkClient(result: .success(Fixtures.listingsPage()))
        let sut = ListingRepositoryImpl(networkClient: client)

        _ = try await sut.fetchListings(query: "velo", page: 2, limit: 20)

        let endpoint = try XCTUnwrap(client.receivedEndpoints.first)
        XCTAssertEqual(client.receivedEndpoints.count, 1)
        XCTAssertEqual(endpoint.path, "/listings")
        XCTAssertEqual(queryItems(of: endpoint.url()), ["page": "2", "limit": "20", "query": "velo"])
    }

    func testConvenienceOverloadSendsNoQuery() async throws {
        let client = MockNetworkClient(result: .success(Fixtures.listingsPage()))
        let sut: ListingRepository = ListingRepositoryImpl(networkClient: client)

        _ = try await sut.fetchListings(page: 1, limit: 3)

        XCTAssertEqual(queryItems(of: client.receivedEndpoints.first?.url()), ["page": "1", "limit": "3"])
    }

    func testMapsResponseToListingPage() async throws {
        let client = MockNetworkClient(result: .success(Fixtures.listingsPage(page: 4, hasMore: true)))
        let sut = ListingRepositoryImpl(networkClient: client)

        let page = try await sut.fetchListings(query: nil, page: 4, limit: 3)

        XCTAssertEqual(page.page, 4)
        XCTAssertEqual(page.id, 4)
        XCTAssertEqual(page.total, 300)
        XCTAssertTrue(page.hasMore)
        XCTAssertEqual(page.items.map(\.id), [1461267313, 2, 3])
        XCTAssertNotNil(page.items[0].imagesUrl?.thumb?.host, "image URLs are resolved to absolute URLs")
    }

    func testLastPageReportsNoMore() async throws {
        let client = MockNetworkClient(result: .success(Fixtures.listingsPage(page: 100, hasMore: false)))
        let sut = ListingRepositoryImpl(networkClient: client)

        let page = try await sut.fetchListings(query: nil, page: 100, limit: 3)

        XCTAssertFalse(page.hasMore)
    }

    func testPropagatesClientError() async {
        let client = MockNetworkClient(result: .failure(CustomError.noInternetConnection))
        let sut = ListingRepositoryImpl(networkClient: client)

        await assertThrows(CustomError.noInternetConnection) {
            try await sut.fetchListings(query: nil, page: 1, limit: 3)
        }
    }
}
