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
        isCompactHeight ? 72 : 92
    }
    
    /// Vertical budget for the whole card (image + meta)
    private var maxPosterCardHeight: CGFloat {
        isCompactHeight ? size.height * 0.55 : size.height * 0.62
    }
    
    /// Portrait poster card width — shrinks with height budget so 2:3 stays intact (no crop)
    var posterWidth: CGFloat {
        let preferred: CGFloat = isRegularWidth
            ? min(380, contentMaxWidth * 0.55)
            : min(340, size.width * 0.78)
        let maxImageHeight = max(96, maxPosterCardHeight - posterMetaHeight)
        let widthFromHeight = maxImageHeight * Self.posterAspect
        return min(preferred, max(140, widthFromHeight))
    }
    
    /// True 2:3 image height for the chosen width
    var posterImageHeight: CGFloat {
        posterWidth / Self.posterAspect
    }
    
    /// Total card height (image + meta)
    var posterHeight: CGFloat {
        posterImageHeight + posterMetaHeight
    }
    
    /// Clearance under chrome / toolbar
    var pickerTopPadding: CGFloat {
        if isCompactHeight { return 28 }
        return isRegularWidth ? 72 : 100
    }
    
    var chromeSpacing: CGFloat {
        isRegularWidth ? 20 : 12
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
