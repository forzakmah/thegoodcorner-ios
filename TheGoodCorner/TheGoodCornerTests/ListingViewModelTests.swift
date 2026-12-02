//
//  ListingViewModelTests.swift
//  TheGoodCornerTests
//

import XCTest
@testable import TheGoodCorner

@MainActor
final class ListingViewModelTests: XCTestCase {

    private var listingRepository: MockListingRepository!
    private var sut: ListingViewModel!

    override func setUp() {
        super.setUp()
        listingRepository = MockListingRepository()
        sut = ListingViewModel(
            listingRepository: listingRepository,
            categoryRepository: MockCategoryRepository(),
            loadingDelay: 0
        )
    }

    override func tearDown() {
        sut = nil
        listingRepository = nil
        super.tearDown()
    }

    // MARK: First page

    func testLoadShowsFirstPageAndRequestsPageOneWithLimit() async {
        listingRepository.pages[1] = .page(ids: [1, 2], hasMore: true)

        await sut.load()

        XCTAssertEqual(sut.items.map(\.id), [1, 2])
        XCTAssertEqual(sut.page, 1)
        XCTAssertTrue(sut.canLoadMore)
        XCTAssertEqual(listingRepository.calls, [.init(query: "", page: 1, limit: 20)])
    }

    func testFirstPageErrorShowsErrorState() async {
        listingRepository.pages[1] = .failure(CustomError.serverError)

        await sut.load()

        guard case .error = sut.listingState else {
            return XCTFail("Expected error state, got \(sut.listingState)")
        }
        XCTAssertFalse(sut.canLoadMore)
    }

    // MARK: Next pages

    func testLoadMoreAppendsNextPage() async throws {
        listingRepository.pages[1] = .page(ids: [1, 2], hasMore: true)
        listingRepository.pages[2] = .page(ids: [3, 4], hasMore: false)
        await sut.load()

        sut.loadMoreIfNeeded()
        try await waitUntil { self.sut.page == 2 }

        XCTAssertEqual(sut.items.map(\.id), [1, 2, 3, 4])
        XCTAssertEqual(sut.paginationState, .idle)
        XCTAssertFalse(sut.canLoadMore)
        XCTAssertEqual(listingRepository.calls.last, .init(query: "", page: 2, limit: 20))
    }

    func testItemAlreadyLoadedIsNotAddedTwice() async throws {
        listingRepository.pages[1] = .page(ids: [1, 2], hasMore: true)
        listingRepository.pages[2] = .page(ids: [2, 3], hasMore: false)
        await sut.load()

        sut.loadMoreIfNeeded()
        try await waitUntil { self.sut.page == 2 }

        XCTAssertEqual(sut.items.map(\.id), [1, 2, 3])
    }

    func testNoRequestWhenThereIsNoMorePage() async throws {
        listingRepository.pages[1] = .page(ids: [1], hasMore: false)
        await sut.load()

        sut.loadMoreIfNeeded()
        try await Task.sleep(nanoseconds: 50_000_000)

        XCTAssertEqual(listingRepository.calls.count, 1)
        XCTAssertEqual(sut.paginationState, .idle)
    }

    func testNextPageErrorKeepsItemsAndRetryRequestsSamePage() async throws {
        listingRepository.pages[1] = .page(ids: [1, 2], hasMore: true)
        listingRepository.pages[2] = .failure(CustomError.noInternetConnection)
        await sut.load()

        sut.loadMoreIfNeeded()
        try await waitUntil { self.sut.paginationState != .loading }

        guard case .error = sut.paginationState else {
            return XCTFail("Expected load-more error, got \(sut.paginationState)")
        }
        XCTAssertEqual(sut.items.map(\.id), [1, 2])

        // No automatic retry while in error: only the footer's "Réessayer" retries.
        sut.loadMoreIfNeeded()
        XCTAssertEqual(listingRepository.calls.count, 2)

        listingRepository.pages[2] = .page(ids: [3], hasMore: false)
        sut.retryLoadMore()
        try await waitUntil { self.sut.page == 2 }

        XCTAssertEqual(sut.items.map(\.id), [1, 2, 3])
        XCTAssertEqual(listingRepository.calls.map(\.page), [1, 2, 2])
    }

    // MARK: Search and refresh

    func testSearchSendsQueryAndRestartsAtPageOne() async throws {
        listingRepository.pages[1] = .page(ids: [1, 2], hasMore: true)
        listingRepository.pages[2] = .page(ids: [3], hasMore: true)
        await sut.load()
        sut.loadMoreIfNeeded()
        try await waitUntil { self.sut.page == 2 }

        listingRepository.pages[1] = .page(ids: [10], hasMore: false)
        sut.query = "  velo "
        sut.search()
        try await waitUntil { self.sut.items.map(\.id) == [10] }

        XCTAssertEqual(sut.page, 1)
        XCTAssertEqual(listingRepository.calls.last, .init(query: "velo", page: 1, limit: 20))
    }

    func testLoadAfterPagingRestartsAtPageOne() async throws {
        listingRepository.pages[1] = .page(ids: [1], hasMore: true)
        listingRepository.pages[2] = .page(ids: [2], hasMore: true)
        await sut.load()
        sut.loadMoreIfNeeded()
        try await waitUntil { self.sut.page == 2 }

        await sut.load()

        XCTAssertEqual(sut.page, 1)
        XCTAssertEqual(sut.items.map(\.id), [1])
        XCTAssertEqual(listingRepository.calls.last?.page, 1)
    }

    // MARK: Helpers

    /// Polls until `condition` is true: the next page is loaded by a Task the view model starts itself.
    private func waitUntil(
        timeout: TimeInterval = 1,
        _ condition: @escaping () -> Bool,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline {
                XCTFail("Condition not met within \(timeout)s", file: file, line: line)
                return
            }
            try await Task.sleep(nanoseconds: 5_000_000)
        }
    }
}

// MARK: - Mocks

@MainActor
private final class MockListingRepository: ListingRepository {
    struct Call: Equatable {
        let query: String?
        let page: Int
        let limit: Int
    }

    var pages: [Int: Result<ListingPage, Error>] = [:]
    private(set) var calls: [Call] = []

    func fetchListings(query: String?, page: Int, limit: Int) async throws -> ListingPage {
        calls.append(Call(query: query, page: page, limit: limit))
        guard let result = pages[page] else {
            throw CustomError.httpStatus(404)
        }
        return try result.get()
    }
}

@MainActor
private final class MockCategoryRepository: CategoryRepository {
    func fetchCategories() async throws -> [TheGoodCorner.Category] {
        [Category(id: 1, name: "Vehicule")]
    }
}

private extension Result where Success == ListingPage, Failure == Error {
    static func page(ids: [Int], hasMore: Bool) -> Self {
        .success(ListingPage(
            items: ids.map { id in
                Listing(
                    id: id,
                    title: "Listing \(id)",
                    description: "",
                    categoryId: 1,
                    isUrgent: false,
                    price: 10,
                    imagesUrl: nil,
                    createdAt: Date(timeIntervalSince1970: 0)
                )
            },
            page: 0,
            total: 100,
            hasMore: hasMore
        ))
    }
}
