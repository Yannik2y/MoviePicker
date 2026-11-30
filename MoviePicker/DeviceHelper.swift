//
//  DeviceHelper.swift
//  MoviePicker
//
//  Size-class and geometry-based layout helpers for iPhone and iPadOS
//

import SwiftUI

/// Layout metrics derived from size class and available size (Split View / Stage Manager safe)
struct AdaptiveLayoutMetrics {
    let horizontalSizeClass: UserInterfaceSizeClass?
    let verticalSizeClass: UserInterfaceSizeClass?
    let size: CGSize
    
    /// TMDB / theatrical poster aspect (width:height)
    static let posterAspect: CGFloat = 2.0 / 3.0
    
    var isRegularWidth: Bool {
        horizontalSizeClass == .regular
    }
    
    var isCompactHeight: Bool {
        verticalSizeClass == .compact
    }
    
    /// Centered readable column on wide windows
    var contentMaxWidth: CGFloat {
        isRegularWidth ? min(size.width, 720) : size.width
    }
    
    /// Meta band under the poster image
    var posterMetaHeight: CGFloat {
        isCompactHeight ? 64 : 80
    }
    
    /// Preferred max width before height fitting
    private var preferredPosterWidth: CGFloat {
        if isRegularWidth {
            return min(380, contentMaxWidth * 0.55)
        }
        return min(320, size.width * 0.86)
    }
    
    /// Portrait poster card width — always fits a full 2:3 image + meta inside `size`
    var posterWidth: CGFloat {
        let maxImageHeight = max(96, size.height - posterMetaHeight)
        let widthFromHeight = maxImageHeight * Self.posterAspect
        return min(preferredPosterWidth, max(140, widthFromHeight))
    }
    
    /// True 2:3 image height for the chosen width
    var posterImageHeight: CGFloat {
        posterWidth / Self.posterAspect
    }
    
    /// Total card height (image + meta)
    var posterHeight: CGFloat {
        posterImageHeight + posterMetaHeight
    }
    
    /// Compact top inset under segmented control / nav (Tab shell — not the old hamburger clearance)
    var pickerTopPadding: CGFloat {
        if isCompactHeight { return 8 }
        return isRegularWidth ? 12 : 8
    }
    
    var chromeSpacing: CGFloat {
        isRegularWidth ? 16 : 10
    }
    
    var buttonHorizontalPadding: CGFloat {
        isRegularWidth ? 28 : 20
    }
    
    var menuPanelWidth: CGFloat {
        min(320, size.width * 0.4)
    }
    
    var secretHitSize: CGFloat {
        isRegularWidth ? 72 : 56
    }
    
    /// Metrics whose `size` is the poster slot after chrome — use for card sizing.
    func fittingPosterSlot(_ slot: CGSize) -> AdaptiveLayoutMetrics {
        AdaptiveLayoutMetrics(
            horizontalSizeClass: horizontalSizeClass,
            verticalSizeClass: verticalSizeClass,
            size: CGSize(
                width: max(0, slot.width),
                height: max(0, slot.height)
            )
        )
    }
}

/// Legacy idiom helpers (prefer AdaptiveLayoutMetrics for layout)
enum DeviceHelper {
    static var isiPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }
    
    static var isiPhone: Bool {
        UIDevice.current.userInterfaceIdiom == .phone
    }
}

/// Chooses horizontal vs vertical content based on size class
struct AdaptiveStack<Content: View>: View {
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    let horizontalContent: Content
    let verticalContent: Content
    
    init(@ViewBuilder horizontal: () -> Content, @ViewBuilder vertical: () -> Content) {
        self.horizontalContent = horizontal()
        self.verticalContent = vertical()
    }
    
    var body: some View {
        if horizontalSizeClass == .regular {
            horizontalContent
        } else {
            verticalContent
        }
    }
}
