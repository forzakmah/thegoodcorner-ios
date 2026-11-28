//
//  CustomError.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

import Foundation

nonisolated enum CustomError: Error, Equatable {
    case invalidEndpoint
    case decodingError
    case serverError
    case noInternetConnection
    case unknownError
    case httpStatus(Int)
}
