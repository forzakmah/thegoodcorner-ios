//
//  NetworkManager.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//

import Foundation

nonisolated protocol NetworkClient: Sendable {
    func request<T: Decodable & Sendable>(_ endpoint: EndPoint) async throws -> T
}

nonisolated final class NetworkManager: NetworkClient {
    /// Convenience instance for the app. Prefer injecting a `NetworkClient`.
    static let shared = NetworkManager()

    private let session: URLSession
    private let jsonDecoder: JSONDecoder

    init(
        session: URLSession = NetworkManager.makeDefaultSession(),
        decoder: JSONDecoder = .api
    ) {
        self.session = session
        self.jsonDecoder = decoder
    }

    static func makeDefaultSession() -> URLSession {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 15
        return URLSession(configuration: configuration)
    }

    /// `@concurrent` runs the request and JSON decoding off the main actor.
    @concurrent
    func request<T: Decodable & Sendable>(_ endPoint: EndPoint) async throws -> T {
        guard let url = endPoint.url() else {
            throw CustomError.invalidEndpoint
        }
        var request = URLRequest(url: url)
        request.httpMethod = endPoint.httpMethod.rawValue
        for (key, value) in endPoint.headers {
            request.addValue(value, forHTTPHeaderField: key)
        }
        request.httpBody = endPoint.body

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw Self.map(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw CustomError.unknownError
        }
        switch httpResponse.statusCode {
        case 200 ..< 300: break
        case 500..<600: throw CustomError.serverError
        default: throw CustomError.httpStatus(httpResponse.statusCode)
        }

        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch {
            throw CustomError.decodingError
        }
    }

    /// Converts transport errors into `CustomError`.
    /// Cancellation is rethrown as `CancellationError` so callers can ignore it
    /// (e.g. when SwiftUI cancels a `.task` because the view disappeared).
    private static func map(_ error: any Error) -> any Error {
        guard let urlError = error as? URLError else {
            return error is CancellationError ? error : CustomError.unknownError
        }
        switch urlError.code {
        case .cancelled:
            return CancellationError()
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
            return CustomError.noInternetConnection
        case .timedOut, .cannotConnectToHost, .cannotFindHost, .badServerResponse:
            return CustomError.serverError
        case .badURL, .unsupportedURL:
            return CustomError.invalidEndpoint
        default:
            return CustomError.unknownError
        }
    }
}
