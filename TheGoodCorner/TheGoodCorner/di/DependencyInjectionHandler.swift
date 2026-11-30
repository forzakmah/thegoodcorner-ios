//
//  DependencyInjectionHandler.swift
//  TheGoodCorner
//
//  Created by mahmoud on 29/11/2026.
//
import Foundation

final class DependencyInjectionHandler {
    
    private let networkClient: NetworkClient
    private let listingRepository: ListingRepository
    private let categoryRepository: CategoryRepository
    
    let listingViewModel: ListingViewModel
    
    // add viewModel here and inject listing and category repo
    init(networkClient: NetworkClient = NetworkManager.shared) {
        self.networkClient = networkClient
        self.listingRepository = ListingRepositoryImpl(networkClient: networkClient)
        self.categoryRepository = CategoryRepositoryImpl(networkClient: networkClient)
        self.listingViewModel = ListingViewModel(listingRepository: listingRepository, categoryRepository: categoryRepository)
    }
}
