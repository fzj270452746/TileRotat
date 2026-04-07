//
//  WagerOption.swift
//  TileRotat
//

import Foundation

// MARK: - Single Circle Wager Options

enum SigilWager: Equatable {
    case suitPrediction(SigilSuit)
    case parityPrediction(Bool) // true = odd, false = even
    case numeralPrediction(Int) // 1-9

    func adjudicateMatch(against stone: FacetStone) -> Bool {
        switch self {
        case .suitPrediction(let suit):
            return stone.sigil == suit
        case .parityPrediction(let isOdd):
            return stone.isOddNumeral == isOdd
        case .numeralPrediction(let value):
            return stone.numeral == value
        }
    }
}

struct MonoRingWagerBundle {
    var suitStake: SigilSuit?
    var parityStake: Bool? // nil = not selected, true = odd, false = even
    var numeralStake: Int?

    var activeStakeCount: Int {
        var tally = 0
        if suitStake != nil { tally += 1 }
        if parityStake != nil { tally += 1 }
        if numeralStake != nil { tally += 1 }
        return tally
    }

    var hasAnyStake: Bool {
        activeStakeCount > 0
    }

    func adjudicateVerdict(against stone: FacetStone) -> Int {
        guard hasAnyStake else { return 0 }

        var concordant = 0
        var totalStaked = 0

        if let suit = suitStake {
            totalStaked += 1
            if stone.sigil == suit { concordant += 1 }
        }
        if let parity = parityStake {
            totalStaked += 1
            if stone.isOddNumeral == parity { concordant += 1 }
        }
        if let numeral = numeralStake {
            totalStaked += 1
            if stone.numeral == numeral { concordant += 1 }
        }

        guard concordant == totalStaked else { return 0 }

        switch totalStaked {
        case 1: return 10
        case 2: return 20
        case 3: return 50
        default: return 0
        }
    }
}

// MARK: - Two Circles Wager Options

enum DualRingWager: String, CaseIterable {
    case grandeur = "Big"     // sum > 9
    case diminutive = "Small" // sum <= 9
    case twinEcho = "Pair"    // same suit and value

    var placard: String { rawValue }

    func adjudicateMatch(stone1: FacetStone, stone2: FacetStone) -> Bool {
        switch self {
        case .grandeur:
            return (stone1.numeral + stone2.numeral) > 9
        case .diminutive:
            return (stone1.numeral + stone2.numeral) <= 9
        case .twinEcho:
            return stone1 == stone2
        }
    }

    var rewardBounty: Int {
        switch self {
        case .grandeur, .diminutive: return 20
        case .twinEcho: return 100
        }
    }
}
