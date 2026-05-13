import SwiftUI

struct RollingNumberText: View {
    let value: Int
    let fontSize: CGFloat
    let color: Color

    private var digits: [Character] {
        Array(String(max(value, 0)))
    }

    var body: some View {
        HStack(spacing: 1) {
            ForEach(Array(digits.enumerated()), id: \.offset) { _, digit in
                if let number = Int(String(digit)) {
                    RollingDigit(number: number, fontSize: fontSize, color: color)
                } else {
                    Text(String(digit))
                        .font(.system(size: fontSize, weight: .bold, design: .rounded))
                        .foregroundColor(color)
                }
            }
        }
        .animation(.kirockSpring, value: value)
        .accessibilityLabel(Text("\(value)"))
    }
}

private struct RollingDigit: View {
    let number: Int
    let fontSize: CGFloat
    let color: Color

    private var digitHeight: CGFloat {
        fontSize * 1.14
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(0..<10) { digit in
                Text("\(digit)")
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .frame(height: digitHeight)
            }
        }
        .offset(y: -CGFloat(number) * digitHeight)
        .frame(width: fontSize * 0.62, height: digitHeight, alignment: .top)
        .clipped()
    }
}
