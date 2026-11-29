//
//  Fixtures.swift
//  TheGoodCornerTests
//

import Foundation

/// JSON payloads mirroring server/swagger.yaml, kept inline so tests need no bundle resources or running server.
enum Fixtures {
    /// `2019-11-05T15:56:59Z`
    static let creationDate = Date(timeIntervalSince1970: 1_572_969_419)

    /// Page 1 of 3 items:
    /// - item 0: swagger example (both images)
    /// - item 1: `images_url: null`, urgent
    /// - item 2: only a `thumb` image
    static func listingsPage(page: Int = 1, hasMore: Bool = true) -> Data {
        Data("""
        {
          "total": 300,
          "page": \(page),
          "limit": 3,
          "has_more": \(hasMore),
          "items": [
            {
              "id": 1461267313,
              "category_id": 4,
              "title": "Statue homme noir assis en platre polychrome",
              "description": "Magnifique statuette en terre cuite et platre polychrome.",
              "price": 140.0,
              "creation_date": "2019-11-05T15:56:59Z",
              "is_urgent": false,
              "images_url": {
                "small": "/images/ad-small/b044c1a3ff14881709f4a53722b754791a26bb0e.jpg",
                "thumb": "/images/ad-thumb/b044c1a3ff14881709f4a53722b754791a26bb0e.jpg"
              }
            },
            {
              "id": 2,
              "category_id": 8,
              "title": "No images",
              "description": "Listing without images",
              "price": 10,
              "creation_date": "2019-11-05T15:56:59Z",
              "is_urgent": true,
              "images_url": null
            },
            {
              "id": 3,
              "category_id": 1,
              "title": "Thumb only",
              "description": "Listing with only a thumbnail",
              "price": 25.5,
              "creation_date": "2019-11-05T15:56:59Z",
              "is_urgent": false,
              "images_url": { "small": null, "thumb": "/images/ad-thumb/t3.jpg" }
            }
          ]
        }
        """.utf8)
    }

    static let categories = Data("""
    [
      { "id": 1, "name": "Vehicule" },
      { "id": 8, "name": "Multimedia" }
    ]
    """.utf8)

    static let listingWithInvalidDate = Data("""
    {
      "id": 1, "category_id": 1, "title": "t", "description": "d", "price": 1,
      "creation_date": "05/11/2019 15:56", "is_urgent": false, "images_url": null
    }
    """.utf8)

    static let listingMissingCreationDate = Data("""
    {
      "id": 1, "category_id": 1, "title": "t", "description": "d", "price": 1,
      "is_urgent": false, "images_url": null
    }
    """.utf8)

    static let malformedJSON = Data("{ \"items\": [".utf8)
}
