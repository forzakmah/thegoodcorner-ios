//
//  CategoryRepository.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

protocol CategoryRepository: Sendable {
    func fetchCategories() async throws -> [Category]
}

final class CategoryRepositoryImpl: CategoryRepository {
    
    private let networkClient: NetworkClient
    
    init(networkClient: NetworkClient = NetworkManager.shared) {
        self.networkClient = networkClient
    }
    
    func fetchCategories() async throws -> [Category] {
        let dtos: [CategoryNetwork] = try await networkClient.request(EndPoint.API.categories.endpoint)
        return dtos.map{ Category.init(dto: $0) }
    }
}
