//
//  Listing.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//
import Foundation

struct Listing: Identifiable, Hashable, Sendable {
    
    struct ImagesURL: Hashable, Sendable {
        let small: URL?
        let thumb: URL?
     }
     
    let id: Int
    let title: String
    let description: String
    let categoryId: Int
    let isUrgent: Bool
    let price: Double
    let imagesUrl: Listing.ImagesURL?
    let createdAt: Date
}
