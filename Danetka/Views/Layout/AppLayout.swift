import SwiftUI

/// Shared spacing for readable, non-overlapping layouts on all iPhone widths.
enum AppLayout {
    static func horizontalPadding(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 16 : 20
    }

    static func sectionSpacing(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 16 : 20
    }

    static func cardPadding(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 14 : 20
    }

    static func categoryHeroHeight(sizeClass: UserInterfaceSizeClass?) -> CGFloat {
        sizeClass == .compact ? 100 : 112
    }
}
