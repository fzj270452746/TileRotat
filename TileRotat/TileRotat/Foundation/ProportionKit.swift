//
//  ProportionKit.swift
//  TileRotat
//

import UIKit

struct ProportionKit {

    static var canvasWidth: CGFloat {
        UIScreen.main.bounds.width
    }

    static var canvasHeight: CGFloat {
        UIScreen.main.bounds.height
    }

    static let referenceWidth: CGFloat = 375.0

    static func calibrate(_ dimension: CGFloat) -> CGFloat {
        dimension * (canvasWidth / referenceWidth)
    }

    static func meridianRadius(forVolume volume: Int, in bounds: CGSize) -> CGFloat {
        let compactDim = min(bounds.width, bounds.height)
        let fraction: CGFloat
        switch volume {
        case 8:  fraction = 0.32
        case 10: fraction = 0.34
        case 12: fraction = 0.36
        case 16: fraction = 0.38
        default: fraction = 0.34
        }
        return compactDim * fraction
    }

    static func facetExtent(forVolume volume: Int, in bounds: CGSize) -> CGFloat {
        let compactDim = min(bounds.width, bounds.height)
        let fraction: CGFloat
        switch volume {
        case 8:  fraction = 0.12
        case 10: fraction = 0.10
        case 12: fraction = 0.09
        case 16: fraction = 0.075
        default: fraction = 0.10
        }
        return compactDim * fraction
    }

    static var safeAreaInsets: UIEdgeInsets {
        if #available(iOS 15.0, *) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let keyWindow = windowScene.windows.first(where: { $0.isKeyWindow }) {
                return keyWindow.safeAreaInsets
            }
        } else {
            if let keyWindow = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) {
                return keyWindow.safeAreaInsets
            }
        }
        return .zero
    }
}
