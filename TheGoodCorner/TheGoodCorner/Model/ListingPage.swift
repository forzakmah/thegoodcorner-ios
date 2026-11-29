//
//  ListingPage.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

struct ListingPage: Identifiable, Sendable, Equatable {
    let items: [Listing]
    let page: Int
    let total: Int
    let hasMore: Bool

    var id: Int { page }
}
