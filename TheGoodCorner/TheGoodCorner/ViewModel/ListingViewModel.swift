//
//  HomeViewModel.swift
//  TheGoodCorner
//
//  Created by mahmoud on 29/11/2026.
//
import Combine
import Foundation

final class ListingViewModel: ObservableObject {

    enum State<T> {
        case loading
        case success(T)
        case error(String)
    }

    enum PaginationState: Equatable {
        case idle
        case loading
        case error(String)
    }

    private let limit = 20
    private let prefetchDistance = 5
    private(set) var page = 1

    //MARK: private fields

    private let listingRepository: ListingRepository
    private let categoryRepository: CategoryRepository
    private let loadingDelay: UInt64
    private var refreshTask: Task<Void, Error>?
    private var loadMoreTask: Task<Void, Error>?
    private var searchTask: Task<Void, Error>?
    private var cancellables = Set<AnyCancellable>()
    private var hasMore = false
    private var loadedIds = Set<Int>()

    // MARK: public fields

    @Published var listingState: State<[Listing]> = .loading
    @Published var categoryState: State<[Category]> = .loading
    @Published private(set) var paginationState: PaginationState = .idle
    @Published var query: String = ""
    @Published var filteredCategories: Set<Category> = []

    var categories: [Category] {
        guard case let .success(categories) = categoryState else { return [] }
        return categories
    }

    var items: [Listing] {
        guard case let .success(listings) = listingState else { return [] }

        let categoryIds = Set(filteredCategories.map(\.id))
        if categoryIds.isEmpty {
            return listings
        }
        return listings.filter { categoryIds.contains($0.categoryId) }
    }

    // `true` while the server has more pages for the current search.
    var canLoadMore: Bool {
        hasMore
    }

    var hasActiveFilters: Bool {
        !trimmedQuery.isEmpty || !filteredCategories.isEmpty
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    #if DEBUG
    static let defaultLoadingDelay: UInt64 = 2_000_000_000
    #else
    static let defaultLoadingDelay: UInt64 = 0
    #endif

    init(
        listingRepository: ListingRepository,
        categoryRepository: CategoryRepository,
        loadingDelay: UInt64 = ListingViewModel.defaultLoadingDelay
    ) {
        self.listingRepository = listingRepository
        self.categoryRepository = categoryRepository
        self.loadingDelay = loadingDelay

        $query
            .dropFirst()
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] _ in
                self?.search()
            }
            .store(in: &cancellables)
    }

    func refresh() async {
        refreshTask?.cancel()
        refreshTask = Task { [weak self] in
            guard let self else { return }
            await self.load()
        }
    }

    func load() async {
        listingState = .loading
        categoryState = .loading

        // j'ai ajouté le sleep exprés pour le shimmer effect (Juste pour l'examen du test, pour pouvoir voir l'etat loading)
        if loadingDelay > 0 {
            try? await Task.sleep(nanoseconds: loadingDelay)
        }

        async let categories = fetchCategories()
        async let firstPage: Void = loadFirstPage()

        let (loadedCategories, _) = await (categories, firstPage)

        if let loadedCategories {
            categoryState = .success(loadedCategories)
        }
    }

    func search() {
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            guard let self else { return }
            await self.loadFirstPage()
        }
    }

    private func fetchCategories() async -> [Category]? {
        do {
            return try await categoryRepository.fetchCategories()
        } catch is CancellationError {
            return nil
        } catch {
            categoryState = .error("Impossible de charger les catégories.")
            return nil
        }
    }

    private func loadFirstPage() async {
        cancelLoadMore()
        listingState = .loading

        do {
            let firstPage = try await listingRepository.fetchListings(query: trimmedQuery, page: 1, limit: limit)
            page = 1
            hasMore = firstPage.hasMore
            loadedIds = []
            listingState = .success(uniqueItems(firstPage.items))
        } catch is CancellationError {
            // The screen went away or a newer search replaced this one: keep the current state.
        } catch {
            hasMore = false
            listingState = .error(Self.message(for: error))
        }
    }

    // MARK: Pagination

    func shouldLoadMore(after listing: Listing) -> Bool {
        guard let index = items.lastIndex(where: { $0.id == listing.id }) else { return false }
        return index >= items.count - prefetchDistance
    }

    /// Loads the next page, unless one is already loading, the last one failed, or there is none.
    func loadMoreIfNeeded() {
        guard hasMore, paginationState == .idle, case .success = listingState else { return }

        paginationState = .loading
        loadMoreTask = Task { [weak self] in
            guard let self else { return }
            await self.loadNextPage()
        }
    }

    /// "Réessayer" in the footer after a failed page.
    func retryLoadMore() {
        paginationState = .idle
        loadMoreIfNeeded()
    }

    private func loadNextPage() async {
        do {
            let nextPage = try await listingRepository.fetchListings(query: trimmedQuery, page: page + 1, limit: limit)

            guard !Task.isCancelled, case let .success(listings) = listingState else { return }

            page += 1
            hasMore = nextPage.hasMore
            listingState = .success(listings + uniqueItems(nextPage.items))
            paginationState = .idle
        } catch is CancellationError {
            // cancelLoadMore() already reset the state.
        } catch {
            paginationState = .error(Self.message(for: error))
        }
    }

    private func cancelLoadMore() {
        loadMoreTask?.cancel()
        loadMoreTask = nil
        paginationState = .idle
    }

    /// Items not already on screen, and records their ids.
    private func uniqueItems(_ items: [Listing]) -> [Listing] {
        items.filter { loadedIds.insert($0.id).inserted }
    }

    private static func message(for error: Error) -> String {
        return switch error as? CustomError {
        case .noInternetConnection: "Pas de connexion internet. Vérifiez votre connexion et réessayez."
        case .serverError, .httpStatus: "Le serveur ne répond pas. Réessayez dans quelques instants."
        default: "Une erreur est survenue lors du chargement des annonces."
        }
    }

    func category(by id: Int) -> Category? {
        guard let category = categories.first(where: { $0.id == id }) else { return nil }
        return category
    }

    func filterCategory(_ category: Category) {
        if !filteredCategories.contains(category) {
            filteredCategories.insert(category)
        } else {
            filteredCategories.remove(category)
        }
    }

    func clearFilters() {
        query = ""
        filteredCategories.removeAll()
    }

    deinit {
        refreshTask?.cancel()
        loadMoreTask?.cancel()
        searchTask?.cancel()
    }
}
