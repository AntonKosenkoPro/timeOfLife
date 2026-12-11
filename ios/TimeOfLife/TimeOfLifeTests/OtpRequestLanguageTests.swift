import Testing
import Foundation
@testable import TimeOfLife

/// OTP email language hint: one explicit `Accept-Language` tag on
/// `POST /api/v1/auth/otp/request` (initial send, resend, and Enable Sync
/// share the `RemoteAuthRepository.requestOtp` boundary). The body stays
/// email-only, `requiresAuth` stays false, and no other endpoint carries
/// an explicit hint.
@Suite("OTP request language", .serialized)
struct OtpRequestLanguageTests {

    let baseURL = URL(string: "http://127.0.0.1:8080")!

    // MARK: - Transport: explicit tag lands byte-exact on the wire

    private func captureWireHeader(acceptLanguage: String?) async throws -> String? {
        defer { URLProtocolStub.clear() }
        var header: String?
        URLProtocolStub.responseHandler = { request in
            header = request.value(forHTTPHeaderField: "Accept-Language")
            return (Data(), TestFactories.okResponse(request.url!, status: 202))
        }
        let client = APIClient(
            baseURL: baseURL,
            session: URLProtocolStub.makeSession()
        )
        try await client.sendVoid(
            APIEndpoint(
                method: .post,
                path: "/api/v1/auth/otp/request",
                body: OtpRequestRequest(email: "a@b.com"),
                acceptLanguage: acceptLanguage
            )
        )
        return header
    }

    @Test("explicit tag is sent byte-exact", arguments: ["pt-BR", "es-419", "zh-Hans"])
    func explicitTagSentByteExact(tag: String) async throws {
        #expect(try await captureWireHeader(acceptLanguage: tag) == tag)
    }

    // MARK: - Repository: resolver injection at the shared OTP boundary

    private func requestOtpWithResolver(_ tag: String) async throws -> MockAPIClient.Received {
        let mock = MockAPIClient()
        mock.sendVoidHandler = { _ in }
        let repo = RemoteAuthRepository(client: mock) { tag }
        try await repo.requestOtp(email: "a@b.com")
        return try #require(mock.received.first)
    }

    @Test("resolver tag is set byte-exact", arguments: ["pt-BR", "es-419", "zh-Hans"])
    func resolverTagSetByteExact(tag: String) async throws {
        let request = try await requestOtpWithResolver(tag)
        #expect(request.acceptLanguage == tag)
        #expect(request.path == "/api/v1/auth/otp/request")
        #expect(request.method == .post)
        #expect(request.requiresAuth == false)
        let body = try #require(request.body)
        #expect(try JSONDecoder().decode(OtpRequestRequest.self, from: body).email == "a@b.com")
    }

    @Test("unresolvable localization falls back to en")
    func unresolvableFallsBackToEn() async throws {
        let request = try await requestOtpWithResolver("")
        #expect(request.acceptLanguage == "en")
    }

    @Test("production default resolves a non-empty tag")
    func productionDefaultIsNonEmpty() {
        #expect(!RemoteAuthRepository.defaultOtpLanguage().isEmpty)
    }

    // MARK: - No explicit hint on other endpoints

    @Test("otp/verify carries no explicit language hint")
    func verifyCarriesNoHint() async throws {
        let mock = MockAPIClient()
        mock.sendHandler = { _, _ in TestFactories.makeAuthResponse() }
        let repo = RemoteAuthRepository(client: mock) { "pt-BR" }
        _ = try await repo.verifyOtp(email: "a@b.com", code: "123456")
        #expect(try #require(mock.received.first).acceptLanguage == nil)
    }

    @Test("me carries no explicit language hint")
    func meCarriesNoHint() async throws {
        let mock = MockAPIClient()
        let user = TestFactories.makeUser(id: "u1", email: "user@example.com")
        mock.sendHandler = { _, _ in MeResponse(user: user) }
        let repo = RemoteAuthRepository(client: mock) { "pt-BR" }
        _ = try await repo.me()
        #expect(try #require(mock.received.first).acceptLanguage == nil)
    }
}
