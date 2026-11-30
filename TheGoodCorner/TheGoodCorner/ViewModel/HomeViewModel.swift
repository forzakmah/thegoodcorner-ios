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

        /// `true` once data is on screen: a refresh then keeps it instead of showing loading / error.
       // var isLoaded: Bool {
       //     if case .success = self { return true }
       //     return false
       // }
    }

    //MARK: private attributs
    
    private let listingRepository: ListingRepository
    private let categoryRepository: CategoryRepository
    private var refreshTask: Task<Void, Error>?
    
    // MARK: public attributs
    
    @Published var listingState: State<ListingPage> = .loading
    @Published var categoryState: State<[Category]> = .loading
    @Published var query: String = ""
    @Published var filteredCategories: Set<Category> = []

    var categories: [Category] {
        guard case let .success(categories) = categoryState else { return [] }
        return categories
    }

    var items: [Listing] {
        guard case let .success(listingPage) = listingState else { return [] }

        let categoryIds = Set(filteredCategories.map(\.id))
        let query = trimmedQuery

        if query.isEmpty && categoryIds.isEmpty {
            return listingPage.items
        }

        return listingPage.items.filter { listing in
            let matchesCategory = categoryIds.isEmpty || categoryIds.contains(listing.categoryId)
            let matchesQuery = query.isEmpty
                || listing.title.localizedCaseInsensitiveContains(query)
                || listing.description.localizedCaseInsensitiveContains(query)
            return matchesCategory && matchesQuery
        }
    }

    var hasActiveFilters: Bool {
        !trimmedQuery.isEmpty || !filteredCategories.isEmpty
    }

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    init(listingRepository: ListingRepository, categoryRepository: CategoryRepository) {
        self.listingRepository = listingRepository
        self.categoryRepository = categoryRepository
    }

    func refresh() async {
        refreshTask?.cancel()
        refreshTask = Task<Void, Error> { [weak self] in
            guard let self else { return }
            await self.load()
        }
    }

    func load() async {
        listingState = .loading
        categoryState = .loading
        
        // j'ai ajouté le sleep exprés pour le shimmer effect
        #if DEBUG
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        #endif
        
        async let categories = fetchCategories()
        async let listingPage = fetchListings()
        
        let (loadedCategories, loadedListingPage) = await (categories, listingPage)

        if let loadedCategories {
            categoryState = .success(loadedCategories)
        }
        
        if let loadedListingPage {
            listingState = .success(loadedListingPage)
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

    private func fetchListings() async -> ListingPage? {
        do {
            return try await listingRepository.fetchListings(page: 1, limit: 300)
        } catch is CancellationError {
            // The screen went away or the refresh was cancelled: keep the current state.
            return nil
        } catch {
            listingState = .error(Self.message(for: error))
            return nil
        }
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
    }
}

