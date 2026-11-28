//
//  ListingNetwork.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

import Foundation

nonisolated struct ListingNetwork: Codable, Sendable {

    struct ImagesURL: Codable, Sendable {
        let small: String?
        let thumb: String?
     }
     
    let id: Int
    let title: String
    let description: String
    let categoryId: Int
    let isUrgent: Bool
    let price: Double
    let imagesUrl: ListingNetwork.ImagesURL?
    let createdAt: Date
     
    enum CodingKeys: String, CodingKey {
        case id, title, description, price
        case categoryId = "category_id"
        case isUrgent = "is_urgent"
        case imagesUrl = "images_url"
        case createdAt = "creation_date"
    }
}
