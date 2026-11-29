//
//  CategoryRepositoryTests.swift
//  TheGoodCornerTests
//

import XCTest
@testable import TheGoodCorner

@MainActor
final class CategoryRepositoryTests: XCTestCase {

    func testFetchCategoriesMapsResponse() async throws {
        let client = MockNetworkClient(result: .success(Fixtures.categories))
        let sut = CategoryRepositoryImpl(networkClient: client)

        let categories = try await sut.fetchCategories()

        XCTAssertEqual(categories, [Category(id: 1, name: "Vehicule"), Category(id: 8, name: "Multimedia")])
        XCTAssertEqual(client.receivedEndpoints.first?.path, "/categories")
    }

    func testPropagatesClientError() async {
        let client = MockNetworkClient(result: .failure(CustomError.serverError))
        let sut = CategoryRepositoryImpl(networkClient: client)

        await assertThrows(CustomError.serverError) {
            try await sut.fetchCategories()
        }
    }
}
