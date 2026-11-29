//
//  MapperTests.swift
//  TheGoodCornerTests
//

import XCTest
@testable import TheGoodCorner

@MainActor
final class MapperTests: XCTestCase {
    private let baseURL = URL(string: "https://example.test")!

    private func listingDTOs() throws -> [ListingNetwork] {
        try JSONDecoder.api.decode(ListingResponse.self, from: Fixtures.listingsPage()).items
    }

    func testCategoryMapping() {
        let category = Category(dto: CategoryNetwork(id: 8, name: "Multimedia"))

        XCTAssertEqual(category, Category(id: 8, name: "Multimedia"))
    }

    func testListingCopiesScalarFields() throws {
        let dto = try listingDTOs()[1]
        let listing = Listing(dto: dto, baseURL: baseURL)

        XCTAssertEqual(listing.id, 2)
        XCTAssertEqual(listing.title, "No images")
        XCTAssertEqual(listing.description, "Listing without images")
        XCTAssertEqual(listing.categoryId, 8)
        XCTAssertTrue(listing.isUrgent)
        XCTAssertEqual(listing.price, 10)
        XCTAssertEqual(listing.createdAt, Fixtures.creationDate)
    }

    func testRelativeImagePathsBecomeAbsoluteURLsOnInjectedHost() throws {
        let listing = Listing(dto: try listingDTOs()[0], baseURL: baseURL)

        XCTAssertEqual(
            listing.imagesUrl?.small?.absoluteString,
            "https://example.test/images/ad-small/b044c1a3ff14881709f4a53722b754791a26bb0e.jpg"
        )
        XCTAssertEqual(
            listing.imagesUrl?.thumb?.absoluteString,
            "https://example.test/images/ad-thumb/b044c1a3ff14881709f4a53722b754791a26bb0e.jpg"
        )
    }

    func testThumbOnlyIsKept() throws {
        let listing = Listing(dto: try listingDTOs()[2], baseURL: baseURL)

        XCTAssertNil(listing.imagesUrl?.small)
        XCTAssertEqual(listing.imagesUrl?.thumb?.absoluteString, "https://example.test/images/ad-thumb/t3.jpg")
    }

    func testNullImagesStayNil() throws {
        let listing = Listing(dto: try listingDTOs()[1], baseURL: baseURL)

        XCTAssertNil(listing.imagesUrl)
    }
}
