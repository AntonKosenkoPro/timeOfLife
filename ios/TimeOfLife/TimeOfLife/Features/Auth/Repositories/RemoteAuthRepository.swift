import Foundation

/// `AuthRepository` backed by an `APIClient`. Maps domain calls onto the
/// shared contract's endpoints; does not own tokens — that's `AuthService`.
final class RemoteAuthRepository: AuthRepository {
    /// Resolves the active app localization tag for the OTP email hint.
    /// Injected for deterministic tests; production uses the main bundle's
    /// first preferred localization (same precedent as
    /// `LiveActivityService.requestLocaleIdentifier`), never the device
    /// formatting locale or the full preference list.
    typealias OtpLanguageResolver = @Sendable () -> String

    private let client: APISending
    private let basePath = "/api/v1"
    private let otpLanguage: OtpLanguageResolver

    init(client: APISending, otpLanguage: @escaping OtpLanguageResolver = RemoteAuthRepository.defaultOtpLanguage) {
        self.client = client
        self.otpLanguage = otpLanguage
    }

    /// Production OTP language: the main bundle's active localization,
    /// `en` when unresolvable. No `SCREENSHOT_CAPTURE` override — the
    /// capture build's request-only override must stay out of shipping code.
    nonisolated static func defaultOtpLanguage() -> String {
        Bundle.main.preferredLocalizations.first ?? "en"
    }

    func requestOtp(email: String) async throws {
        // Single shared OTP request boundary: initial send, resend, and
        // Enable Sync all flow through here, so one explicit tag covers
        // them all. Body stays email-only; `requiresAuth` stays false.
        let resolved = otpLanguage()
        let tag = resolved.isEmpty ? "en" : resolved
        try await client.sendVoid(
            APIEndpoint(method: .post, path: "\(basePath)/auth/otp/request",
                        body: OtpRequestRequest(email: email),
                        acceptLanguage: tag)
        )
    }

    func verifyOtp(email: String, code: String) async throws -> AuthSession {
        try await client.send(
            APIEndpoint(method: .post, path: "\(basePath)/auth/otp/verify",
                        body: OtpVerifyRequest(email: email, code: code)),
            as: AuthSession.self
        )
    }

    func appleSignIn(identityToken: String, authorizationCode: String? = nil) async throws -> AuthSession {
        try await client.send(
            APIEndpoint(method: .post, path: "\(basePath)/auth/apple",
                        body: AppleSignInRequest(identityToken: identityToken, authorizationCode: authorizationCode)),
            as: AuthSession.self
        )
    }

    func refresh(refreshToken: String, attemptId: String) async throws -> AuthSession {
        try await client.send(
            APIEndpoint(method: .post, path: "\(basePath)/auth/refresh",
                        body: RefreshRequest(refreshToken: refreshToken, refreshAttemptId: attemptId)),
            as: AuthSession.self
        )
    }

    func logout() async throws {
        try await client.sendVoid(
            APIEndpoint.value(method: .post, path: "\(basePath)/auth/logout", requiresAuth: true)
        )
    }

    func me() async throws -> MeResponse {
        try await client.send(
            APIEndpoint.value(method: .get, path: "\(basePath)/auth/me", requiresAuth: true),
            as: MeResponse.self
        )
    }

    func deleteAccount() async throws -> AccountDeletionOutcome {
        let (data, statusCode) = try await client.sendRaw(
            APIEndpoint.value(method: .delete, path: "\(basePath)/auth/account", requiresAuth: true)
        )
        switch statusCode {
        case 204:
            return .completed
        case 202:
            // 202 without an explicit `account_deleted: true` body is NOT
            // deletion evidence — fail loudly instead of announcing success.
            let decoded: AccountDeletionResponse
            do {
                decoded = try JSONDecoder().decode(AccountDeletionResponse.self, from: data)
            } catch {
                throw APIError.decoding(underlying: String(describing: error))
            }
            guard decoded.accountDeleted else {
                throw APIError.decoding(underlying: "DELETE /auth/account 202 without account_deleted=true")
            }
            return decoded.appleRevocationPending ? .pendingAppleRevocation : .completed
        default:
            throw APIError.unexpected
        }
    }

    func fetchAccountStatus(statusCredential: String) async throws -> AccountStatusResponse {
        try await client.send(
            APIEndpoint(method: .post, path: "\(basePath)/auth/account/status",
                        customBearer: statusCredential),
            as: AccountStatusResponse.self
        )
    }

    func acquireAppleDeletionCredential(identityToken: String, authorizationCode: String?) async throws {
        try await client.sendVoid(
            APIEndpoint(method: .post, path: "\(basePath)/auth/apple/deletion-credential",
                        body: AppleDeletionCredentialRequest(
                            identityToken: identityToken,
                            authorizationCode: authorizationCode
                        ),
                        requiresAuth: true)
        )
    }
}
