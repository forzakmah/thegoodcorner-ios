//
//  ListingRepository.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

protocol ListingRepository: Sendable {
    func fetchListings(query: String?, page: Int, limit: Int) async throws -> ListingPage
}

final class ListingRepositoryImpl: ListingRepository {
    private let networkClient: NetworkClient
    
    init(networkClient: NetworkClient = NetworkManager.shared) {
        self.networkClient = networkClient
    }
    
    func fetchListings(query: String?, page: Int, limit: Int) async throws -> ListingPage {
        let endPoint = EndPoint.API.listings(pagination: .init(page: page, limit: limit), query: query).endpoint
        let response: ListingResponse = try await networkClient.request(endPoint)
        return ListingPage(items: response.items.map { Listing(dto: $0) },
                           page: response.page,
                           total: response.total,
                           hasMore: response.hasMore)
    }
}

extension ListingRepository {
    func fetchListings(page: Int, limit: Int) async throws -> ListingPage {
        try await fetchListings(query: nil, page: page, limit: limit)
    }
}
