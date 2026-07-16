import SwiftUI

/// The unglamorous moments — first launch, content loading, no connection —
/// given the same warmth as the rest of the app (docs/DESIGN_LANGUAGE.md).
/// Kids see Feeny and a calm message, never a stock spinner or a raw error.

/// Three dots that breathe in sequence while content loads. Purely
/// decorative, so it simply holds still under Reduce Motion.
private struct BobbingDots: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var lit = false

    var body: some View {
        HStack(spacing: Theme.Space.s) {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .fill(Theme.accent.opacity(lit ? 0.9 : 0.3))
                    .frame(width: 14, height: 14)
                    .scaleEffect(lit ? 1.0 : 0.7)
                    .animation(
                        reduceMotion
                            ? nil
                            : .easeInOut(duration: 0.6)
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.18),
                        value: lit
                    )
            }
        }
        // Modifier-form animation only — an imperative withAnimation(.repeatForever)
        // never settles and deadlocks XCUITest's wait-for-idle (see Slice 2).
        .onAppear { lit = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading")
    }
}

/// Designed loading state: Feeny keeps the kid company while the pack loads.
struct FeenyLoadingState: View {
    var message: String = "Getting your adventures ready…"

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            FeenyMascot(pose: .idle, size: 150)
            Text(message)
                .font(Theme.body(24))
                .foregroundStyle(Theme.ink.opacity(0.7))
                .multilineTextAlignment(.center)
            BobbingDots()
        }
        .padding(Theme.Space.xl)
    }
}

/// Designed offline/sync-failed state — only reachable when there is nothing
/// cached to fall back on (bundled packs normally prevent this). Warm and
/// honest, with one big retry. Never a red error.
struct FeenyOfflineState: View {
    var onRetry: () -> Void

    var body: some View {
        VStack(spacing: Theme.Space.l) {
            FeenyMascot(pose: .idle, size: 150)
            VStack(spacing: Theme.Space.s) {
                Text("Can't reach the internet")
                    .font(Theme.title(28))
                    .foregroundStyle(Theme.ink)
                Text("Let's try again in a moment.")
                    .font(Theme.body(22))
                    .foregroundStyle(Theme.ink.opacity(0.65))
            }
            .multilineTextAlignment(.center)

            Button(action: onRetry) {
                Text("Try Again")
                    .font(Theme.title(24))
                    .foregroundStyle(.white)
                    .padding(.horizontal, Theme.Space.xxl)
                    .frame(height: Theme.minTouchTarget)
                    .background(Capsule().fill(Theme.accent))
            }
            .buttonStyle(SquishyButtonStyle())
            .accessibilityIdentifier("offline-retry")
        }
        .padding(Theme.Space.xl)
    }
}
