//
//  Mappers.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//
import Foundation

extension Category {
    init(dto: CategoryNetwork) {
        self.init(id: dto.id, name: dto.name)
    }
}

extension Listing {
    init(dto: ListingNetwork, baseURL: URL = APIConfig.baseURL) {
       
        func resolve(_ path: String?) -> URL? {
            path.flatMap { URL(string: $0, relativeTo: baseURL)?.absoluteURL }
        }
        
        let imagesUrl = dto.imagesUrl.map {
            ImagesURL(small: resolve($0.small), thumb: resolve($0.thumb))
        }
        
        self.init(id: dto.id,
                  title: dto.title,
                  description: dto.description,
                  categoryId: dto.categoryId,
                  isUrgent: dto.isUrgent,
                  price: dto.price,
                  imagesUrl: imagesUrl,
                  createdAt: dto.createdAt)
    }
}

