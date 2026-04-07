//
//  ChromaTheme.swift
//  TileRotat
//

import UIKit

struct ChromaTheme {

    // MARK: - Luminance Palette

    static let ivoryMist = UIColor(hex: "#FFF8F0")
    static let pearlFog = UIColor(hex: "#F5F0EB")
    static let jadeVerdigris = UIColor(hex: "#2ECC71")
    static let ceruleanDepth = UIColor(hex: "#3498DB")
    static let coralEmber = UIColor(hex: "#FF6B6B")
    static let aurumGleam = UIColor(hex: "#F1C40F")
    static let amethystVeil = UIColor(hex: "#9B59B6")
    static let obsidianInk = UIColor(hex: "#2C3E50")
    static let slateWhisper = UIColor(hex: "#95A5A6")
    static let snowCrest = UIColor.white
    static let cinnabarFlare = UIColor(hex: "#E74C3C")
    static let mintBreeze = UIColor(hex: "#A8E6CF")
    static let sapphireGlow = UIColor(hex: "#2980B9")
    static let honeyAmber = UIColor(hex: "#F39C12")

    // MARK: - Gradient Palettes

    static var verdantSeaGradient: [CGColor] {
        [jadeVerdigris.cgColor, ceruleanDepth.cgColor]
    }

    static var sunriseBlushGradient: [CGColor] {
        [coralEmber.cgColor, honeyAmber.cgColor]
    }

    static var twilightOrchidGradient: [CGColor] {
        [amethystVeil.cgColor, ceruleanDepth.cgColor]
    }

    static var meadowDawnGradient: [CGColor] {
        [mintBreeze.cgColor, jadeVerdigris.cgColor]
    }

    static var goldenEmberGradient: [CGColor] {
        [aurumGleam.cgColor, honeyAmber.cgColor]
    }

    // MARK: - Typography

    static func monarchFont(magnitude: CGFloat, heft: UIFont.Weight = .bold) -> UIFont {
        UIFont.systemFont(ofSize: magnitude, weight: heft)
    }

    static func roundedMonarchFont(magnitude: CGFloat, heft: UIFont.Weight = .bold) -> UIFont {
        if let descriptor = UIFont.systemFont(ofSize: magnitude, weight: heft)
            .fontDescriptor.withDesign(.rounded) {
            return UIFont(descriptor: descriptor, size: magnitude)
        }
        return UIFont.systemFont(ofSize: magnitude, weight: heft)
    }

    // MARK: - Corner Radius

    static let petalRadius: CGFloat = 16
    static let gemRadius: CGFloat = 12
    static let dewRadius: CGFloat = 8

    // MARK: - Shadow

    static func applySilhouette(to layer: CALayer,
                                 tint: UIColor = obsidianInk,
                                 blur: CGFloat = 10,
                                 drift: CGSize = CGSize(width: 0, height: 4),
                                 opacity: Float = 0.15) {
        layer.shadowColor = tint.cgColor
        layer.shadowRadius = blur
        layer.shadowOffset = drift
        layer.shadowOpacity = opacity
        layer.masksToBounds = false
    }
}

// MARK: - UIColor Hex Extension

extension UIColor {
    convenience init(hex: String) {
        var sanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if sanitized.hasPrefix("#") {
            sanitized.removeFirst()
        }
        var rgbValue: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&rgbValue)
        self.init(
            red: CGFloat((rgbValue >> 16) & 0xFF) / 255.0,
            green: CGFloat((rgbValue >> 8) & 0xFF) / 255.0,
            blue: CGFloat(rgbValue & 0xFF) / 255.0,
            alpha: 1.0
        )
    }
}
