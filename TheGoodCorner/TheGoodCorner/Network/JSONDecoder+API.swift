//
//  JSONDecoder+API.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

import Foundation

nonisolated extension JSONDecoder {
    static var api: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
