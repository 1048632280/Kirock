import SwiftUI

struct RecordDot: View {
    let isVisible: Bool
    let accent: AppAccent

    var body: some View {
        Circle()
            .fill(isVisible ? accent.color : Color.clear)
            .frame(width: 6, height: 6)
            .animation(.kirockSoft, value: isVisible)
    }
}
