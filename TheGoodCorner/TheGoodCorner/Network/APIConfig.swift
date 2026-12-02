//
//  APIConfig.swift
//  TheGoodCorner
//
//  Created by mahmoud on 28/11/2026.
//
import Foundation

nonisolated enum APIConfig {
    /// Set per build configuration: `API_SCHEME` and `API_HOST` in Debug.xcconfig / Prod.xcconfig,
    /// exposed to the app through the `APIScheme` and `APIHost` keys of Info.plist.
    static let scheme = infoValue(for: "APIScheme")
    static let host = infoValue(for: "APIHost")

    static let baseURL: URL = {
        guard let url = URL(string: "\(scheme)://\(host)") else {
            fatalError("Invalid API base URL \"\(scheme)://\(host)\". Check API_SCHEME and API_HOST in the xcconfig files.")
        }
        return url
    }()

    // A missing value is a build setup mistake: fail at launch, not on the first request.
    private static func infoValue(for key: String) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String, !value.isEmpty else {
            fatalError("\(key) is missing in Info.plist. Check the xcconfig files.")
        }
        return value
    }
}
