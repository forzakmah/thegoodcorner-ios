//
//  ListingScreen.swift
//  TheGoodCorner
//
//  Created by mahmoud on 29/11/2026.
//

import SwiftUI

struct ListingScreen: View {

    @EnvironmentObject var listingViewModel: ListingViewModel

    private var filteredCategories: Set<Category> {
        listingViewModel.filteredCategories
    }

    var body: some View {
        NavigationStack {
            VStack {

                horizontalCategoyList

                switch listingViewModel.listingState {
                    case .loading: LoadingSkeleton()
                    case let .error(errorMessage): errorView(errorMessage)
                    case .success: mainContent
                }
            }
            .navigationTitle("LeBonCoin")
            .searchable(text: $listingViewModel.query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Recherche annonces")
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .autocorrectionDisabled()
            .navigationDestination(for: Listing.self) { listing in
                DetailScreen(listing: listing, category: listingViewModel.category(by: listing.categoryId))
            }
        }
        .task {
            await listingViewModel.load()
        }
    }
    
    private var chipAll: some View {
        Chip("Tout", isSelected: filteredCategories.isEmpty) {
            listingViewModel.filteredCategories.removeAll()
        }
    }

    private var horizontalCategoyList: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 5) {
                switch listingViewModel.categoryState {
                case .loading: CategorySkeleton()
                case .error:
                    Chip("Réessayer", isSelected: false) {
                        Task { await listingViewModel.load() }
                    }
                case let .success(categories):
                    chipAll
                    ForEach(categories) { category in
                        Chip(category.name, isSelected: filteredCategories.contains(category)) {
                            listingViewModel.filterCategory(category)
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    @ViewBuilder
    private var mainContent: some View {
        // Empty only once every page is loaded: with a category filter, the next pages may still have matches.
        if listingViewModel.items.isEmpty && !listingViewModel.canLoadMore {
            emptyListing
        } else {
            List {
                ForEach(listingViewModel.items) { listing in
                    NavigationLink(value: listing) {
                        ListingRow(listing: listing, category: listingViewModel.category(by: listing.categoryId))
                            .onAppear {
                                loadMoreIfNeeded(after: listing)
                            }
                    }
                }

                loadMoreFooter
            }
            .refreshable {
                await listingViewModel.refresh()
            }
        }
    }

    /// Last row of the list: a spinner while there are more pages, or the error with a retry.
    @ViewBuilder
    private var loadMoreFooter: some View {
        switch listingViewModel.paginationState {
        case let .error(message):
            VStack(spacing: 8) {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button("Réessayer") {
                    listingViewModel.retryLoadMore()
                }
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: .infinity)
            .listRowSeparator(.hidden)

        case .idle, .loading:
            if listingViewModel.canLoadMore {
                ProgressView()
                    .frame(maxWidth: .infinity)
                    .listRowSeparator(.hidden)
                    .accessibilityLabel("Chargement de la page suivante")
                    .task(id: listingViewModel.page) {
                        listingViewModel.loadMoreIfNeeded()
                    }
            }
        }
    }

    private var emptyListing: some View {
        VStack(spacing: 10) {
            Image(systemName: listingViewModel.hasActiveFilters ? "magnifyingglass" : "tray")
                .font(.largeTitle.weight(.semibold))
                .accessibilityHidden(true)

            Text(
                listingViewModel.hasActiveFilters
                    ? "Aucune annonce ne correspond à votre recherche"
                    : "Aucune annonce pour le moment"
            )
            .font(.footnote)
            .multilineTextAlignment(.center)

            if listingViewModel.hasActiveFilters {
                Button("Effacer les filtres") {
                    listingViewModel.clearFilters()
                }
                .buttonStyle(.bordered)
            } else {
                Button("Actualiser") {
                    Task { await listingViewModel.load() }
                }
                .buttonStyle(.bordered)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.largeTitle.weight(.semibold))
                .accessibilityHidden(true)

            Text(message)
                .multilineTextAlignment(.center)

            Button("Réessayer") {
                Task {
                    await listingViewModel.load()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func loadMoreIfNeeded(after listing: Listing) {
        if listingViewModel.shouldLoadMore(after: listing) {
            listingViewModel.loadMoreIfNeeded()
        }
    }
}
