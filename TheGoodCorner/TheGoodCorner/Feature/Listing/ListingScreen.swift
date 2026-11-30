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
        if listingViewModel.items.isEmpty {
            emptyListing
        } else {
            List {
                ForEach(listingViewModel.items) { listing in
                    NavigationLink(value: listing) {
                        ListingRow(listing: listing, category: listingViewModel.category(by: listing.categoryId))
                    }
                }
            }
            .refreshable {
                await listingViewModel.refresh()
            }
        }
    }

    private var emptyListing: some View {
        VStack(spacing: 10) {
            Image(systemName: listingViewModel.hasActiveFilters ? "magnifyingglass" : "tray")
                .font(.system(size: 32, weight: .semibold))

            Text(
                listingViewModel.hasActiveFilters
                    ? "Aucune annonce ne correspond à votre recherche"
                    : "Aucune annonce pour le moment"
            )
            .font(.system(size: 12))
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
                .font(.system(size: 32, weight: .semibold))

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
}
