//
//  DTODecodingTests.swift
//  TheGoodCornerTests
//

import XCTest
@testable import TheGoodCorner

final class DTODecodingTests: XCTestCase {
    private let decoder = JSONDecoder.api

    func testListingResponseDecodesSwaggerPayload() throws {
        let response = try decoder.decode(ListingResponse.self, from: Fixtures.listingsPage(page: 1, hasMore: true))

        XCTAssertEqual(response.page, 1)
        XCTAssertEqual(response.limit, 3)
        XCTAssertEqual(response.total, 300)
        XCTAssertTrue(response.hasMore)
        XCTAssertEqual(response.items.count, 3)

        let first = try XCTUnwrap(response.items.first)
        XCTAssertEqual(first.id, 1461267313)
        XCTAssertEqual(first.categoryId, 4)
        XCTAssertEqual(first.title, "Statue homme noir assis en platre polychrome")
        XCTAssertEqual(first.price, 140.0)
        XCTAssertFalse(first.isUrgent)
        XCTAssertEqual(first.createdAt, Fixtures.creationDate)
        XCTAssertEqual(first.imagesUrl?.small, "/images/ad-small/b044c1a3ff14881709f4a53722b754791a26bb0e.jpg")
    }

    func testNullableImagesDecode() throws {
        let items = try decoder.decode(ListingResponse.self, from: Fixtures.listingsPage()).items

        XCTAssertNil(items[1].imagesUrl)
        XCTAssertNil(items[2].imagesUrl?.small)
        XCTAssertEqual(items[2].imagesUrl?.thumb, "/images/ad-thumb/t3.jpg")
    }

    func testMissingRequiredFieldThrows() {
        XCTAssertThrowsError(try decoder.decode(ListingNetwork.self, from: Fixtures.listingMissingCreationDate)) {
            XCTAssertTrue($0 is DecodingError)
        }
    }

    func testNonISO8601DateThrows() {
        XCTAssertThrowsError(try decoder.decode(ListingNetwork.self, from: Fixtures.listingWithInvalidDate))
    }

    /// Documents why the shared `JSONDecoder.api` must be used: a default decoder can't read the API dates.
    func testDefaultDecoderCannotDecodeAPIDates() {
        XCTAssertThrowsError(try JSONDecoder().decode(ListingResponse.self, from: Fixtures.listingsPage()))
    }

    func testCategoriesDecode() throws {
        let categories = try decoder.decode([CategoryNetwork].self, from: Fixtures.categories)

        XCTAssertEqual(categories.map(\.id), [1, 8])
        XCTAssertEqual(categories.map(\.name), ["Vehicule", "Multimedia"])
    }
}
