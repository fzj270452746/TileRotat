//
//  FacetStone.swift
//  TileRotat
//

import Foundation

enum SigilSuit: String, CaseIterable, Codable {
    case circle = "circle"
    case character = "character"
    case bamboo = "bamboo"

    var emblemTitle: String {
        switch self {
        case .circle:    return "Circle"
        case .character: return "Character"
        case .bamboo:    return "Bamboo"
        }
    }
}

struct FacetStone: Equatable, Hashable, Codable {
    let sigil: SigilSuit
    let numeral: Int // 1-9

    var iconographyName: String {
        "\(sigil.rawValue)-tile-\(numeral)"
    }

    var isOddNumeral: Bool {
        numeral % 2 != 0
    }

    static func forgeCompleteDeck() -> [FacetStone] {
        var anthology: [FacetStone] = []
        for suit in SigilSuit.allCases {
            for val in 1...9 {
                anthology.append(FacetStone(sigil: suit, numeral: val))
            }
        }
        return anthology
    }

    static func conscriptRandomBattalion(volume: Int) -> [FacetStone] {
        let fullDeck = forgeCompleteDeck().shuffled()
        return Array(fullDeck.prefix(volume))
    }
}
