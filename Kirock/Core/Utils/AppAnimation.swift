import SwiftUI

extension Animation {
    static var kirockSpring: Animation {
        .spring(response: 0.28, dampingFraction: 0.78, blendDuration: 0.2)
    }

    static var kirockSoft: Animation {
        .easeInOut(duration: 0.25)
    }
}
