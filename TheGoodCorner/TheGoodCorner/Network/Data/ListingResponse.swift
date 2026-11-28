//
//  ListingResponse.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

import Foundation

nonisolated struct ListingResponse: Codable, Sendable {
    
    let page: Int
    let items: [ListingNetwork]
    let limit: Int
    let hasMore: Bool
    let total: Int
    
    enum CodingKeys: String, CodingKey {
        case page, items, limit, total
        case hasMore = "has_more"
    }
}
