import SwiftUI

struct TapButton: View {
    let isDisabled: Bool
    let isSaving: Bool
    let accent: AppAccent
    let action: () -> Void

    @GestureState private var isPressing = false

    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(buttonFill)
                    .frame(width: 224, height: 224)
                    .shadow(
                        color: isDisabled ? Color.black.opacity(0.08) : accent.color.opacity(0.16 + accent.shadowOpacity),
                        radius: isDisabled ? 10 : 26,
                        x: 0,
                        y: isDisabled ? 7 : 18
                    )

                Circle()
                    .stroke(Color.white.opacity(isDisabled ? 0.18 : 0.38), lineWidth: 1.5)
                    .frame(width: 194, height: 194)

                Circle()
                    .stroke(accent.secondaryColor.opacity(isDisabled ? 0.0 : 0.28), lineWidth: 7)
                    .frame(width: 176, height: 176)

                VStack(spacing: 10) {
                    Image(systemName: isDisabled ? "checkmark" : "hand.tap")
                        .font(.system(size: 36, weight: .bold))

                    Text(titleKey)
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.72)
                        .lineLimit(1)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 24)
            }
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .scaleEffect(isPressing && !isDisabled ? 0.92 : 1)
        .animation(.kirockSpring, value: isPressing)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .updating($isPressing) { _, state, _ in
                    state = true
                }
        )
        .accessibilityLabel(Text(titleKey))
    }

    private var titleKey: LocalizedStringKey {
        if isSaving {
            return "home.saving"
        }

        return isDisabled ? "home.completed" : "home.tap"
    }

    private var buttonFill: LinearGradient {
        if isDisabled {
            return LinearGradient(
                colors: [Color.gray.opacity(0.56), Color.gray.opacity(0.38)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }

        return accent.gradient
    }
}
