//
//  NetworkManagerTests.swift
//  TheGoodCornerTests
//

import XCTest
@testable import TheGoodCorner

final class NetworkManagerTests: XCTestCase {
    private var sut: NetworkManager!

    override func setUp() {
        super.setUp()
        sut = NetworkManager(session: URLProtocolStub.makeSession())
    }

    override func tearDown() {
        URLProtocolStub.handler = nil
        sut = nil
        super.tearDown()
    }

    private func stub(statusCode: Int, data: Data = Data()) {
        URLProtocolStub.handler = { request in
            (URLProtocolStub.response(for: request, statusCode: statusCode), data)
        }
    }

    private func stub(error: URLError.Code) {
        URLProtocolStub.handler = { _ in throw URLError(error) }
    }

    private func fetchCategories() async throws -> [CategoryNetwork] {
        try await sut.request(EndPoint.API.categories.endpoint)
    }

    func testSuccessDecodesBodyAndSendsGetWithAcceptHeader() async throws {
        nonisolated(unsafe) var capturedRequest: URLRequest?
        URLProtocolStub.handler = { request in
            capturedRequest = request
            return (URLProtocolStub.response(for: request, statusCode: 200), Fixtures.categories)
        }

        let categories = try await fetchCategories()

        XCTAssertEqual(categories.map(\.name), ["Vehicule", "Multimedia"])
        XCTAssertEqual(capturedRequest?.httpMethod, "GET")
        XCTAssertEqual(capturedRequest?.url?.absoluteString, "http://localhost:8080/categories")
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Accept"), "application/json")
    }

    func testHTTPStatusMapping() async {
        let cases: [(status: Int, expected: CustomError)] = [
            (500, .serverError),
            (503, .serverError),
            (404, .httpStatus(404)),
            (400, .httpStatus(400)),
        ]
        for testCase in cases {
            stub(statusCode: testCase.status, data: Fixtures.categories)
            await assertThrows(testCase.expected) { try await fetchCategories() }
        }
    }

    func testMalformedBodyThrowsDecodingError() async {
        stub(statusCode: 200, data: Fixtures.malformedJSON)

        await assertThrows(CustomError.decodingError) { try await fetchCategories() }
    }

    func testTransportErrorMapping() async {
        let cases: [(code: URLError.Code, expected: CustomError)] = [
            (.notConnectedToInternet, .noInternetConnection),
            (.networkConnectionLost, .noInternetConnection),
            (.timedOut, .serverError),
            (.cannotConnectToHost, .serverError),
            (.badURL, .invalidEndpoint),
            (.secureConnectionFailed, .unknownError),
        ]
        for testCase in cases {
            stub(error: testCase.code)
            await assertThrows(testCase.expected) { try await fetchCategories() }
        }
    }

    func testCancelledRequestThrowsCancellationError() async {
        stub(error: .cancelled)

        do {
            _ = try await fetchCategories()
            XCTFail("Expected CancellationError")
        } catch {
            XCTAssertTrue(error is CancellationError, "got \(error)")
        }
    }
}
