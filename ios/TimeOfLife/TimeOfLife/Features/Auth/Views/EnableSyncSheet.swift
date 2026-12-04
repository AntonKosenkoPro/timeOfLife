import SwiftUI

/// The optional sync enrollment flow (optional-account-sync): offered from
/// guest Profile, presented as a dismissible sheet over the guest shell —
/// never a gate, never blocking tracking. The copy states up front that
/// enabling sync adds on-device history, categories, and tasks to the
/// account automatically, with no separate import prompt afterwards.
///
/// Auth reuses the Welcome/email/Apple screens on a sheet-local
/// navigation stack (the app-level stack is untouched). Signing in flips
/// `SessionStore`, which dismisses the sheet; the gate's adoption branch
/// then runs the handoff while the guest shell stays mounted.
struct EnableSyncSheet: View {
    @EnvironmentObject var container: AppContainer
    @EnvironmentObject var session: SessionStore
    @Environment(\.dismiss)
    private var dismiss
    @StateObject private var sheetNavigation = AppNavigationStack()
    @StateObject private var welcomeVM: WelcomeViewModel

    init(container: AppContainer) {
        _welcomeVM = StateObject(wrappedValue: WelcomeViewModel(
            service: container.authService,
            appleService: container.appleService
        ))
    }

    private var isOffline: Bool { !container.connectivity.isConnected }

    var body: some View {
        AppStack(
            stack: sheetNavigation,
            destination: { route in
                switch route {
                case .emailEntry:
                    EmailEntryView(vm: EmailEntryViewModel(
                        service: container.authService,
                        connectivity: container.connectivity,
                        sessionStore: container.sessionStore
                    ))
                case .otpEntry(let email):
                    OtpEntryView(vm: OtpEntryViewModel(
                        service: container.authService,
                        connectivity: container.connectivity,
                        email: email
                    ))
                }
            },
            root: {
                enrollmentRoot
            }
        )
        .environmentObject(sheetNavigation)
        .environmentObject(container)
        .navigationTitle(L10n.syncEnrollmentTitle.text)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(L10n.syncEnrollmentCancel.text) { dismiss() }
                    .accessibilityIdentifier("EnableSyncCancelButton")
            }
        }
        // Sign-in completes the sheet's job: dismiss and let the gate's
        // adoption branch stage the destination and commit the handoff.
        .onChange(of: session.state) { _, newState in
            if case .signedIn = newState {
                dismiss()
            }
        }
        .accessibilityIdentifier("EnableSyncSheet")
    }

    // The enrollment root intentionally shows no "preparing" progress of
    // its own: signing in dismisses the sheet, and the gate's adoption
    // overlay (preparing/committing/failed + retry) owns progress from
    // there. An in-flight Apple sign-in surfaces through `welcomeVM`
    // (`isLoading` disables both actions; `errorMessage` banners below).
    private var enrollmentRoot: some View {
        ScrollView {
            VStack(spacing: Theme.spacingLarge) {
                Text(L10n.syncEnrollmentMessage.text)
                    .font(.body)
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                AppleSignInButton {
                    Task { await welcomeVM.signInWithApple() }
                }
                .disabled(isOffline || welcomeVM.isLoading)
                .opacity(isOffline || welcomeVM.isLoading ? 0.6 : 1)

                // Same equal-weight pairing as Welcome: Apple first, email
                // second, identical 54 pt filled geometry.
                PrimaryButton(
                    title: L10n.welcomeContinueWithEmail.text,
                    icon: nil,
                    isLoading: false,
                    isDisabled: welcomeVM.isLoading,
                    accessibilityId: "EnableSyncContinueWithEmailButton"
                ) {
                    sheetNavigation.push(.emailEntry)
                }

                if let message = welcomeVM.errorMessage {
                    ErrorBanner(
                        message: message,
                        accessibilityId: "EnableSyncErrorBanner"
                    )
                }
            }
            .padding(.horizontal, Theme.screenHorizontalPadding)
            .padding(.top, Theme.spacingExtraLarge)
            .frame(maxWidth: Theme.maxContentWidth)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.backgroundPrimary.ignoresSafeArea())
        .onAppear { welcomeVM.reset() }
    }
}
