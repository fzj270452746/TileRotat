//
//  OrchidPivot.swift
//  TileRotat
//

import Foundation

final class OrchidPivot {

    // MARK: - Mono Ring Adjudication

    static func adjudicateMonoRing(
        resultStone: FacetStone,
        wagerBundle: MonoRingWagerBundle
    ) -> (score: Int, isVictory: Bool) {
        let score = wagerBundle.adjudicateVerdict(against: resultStone)
        return (score, score > 0)
    }

    // MARK: - Dual Ring Adjudication

    static func adjudicateDualRing(
        topStone: FacetStone,
        bottomStone: FacetStone,
        wager: DualRingWager
    ) -> (score: Int, isVictory: Bool) {
        let matched = wager.adjudicateMatch(stone1: topStone, stone2: bottomStone)
        let score = matched ? wager.rewardBounty : 0
        return (score, matched)
    }

    // MARK: - Fossil Preservation

    static func enshrineFossil(score: Int, variant: String, volume: Int) {
        let fossil = ScoreFossil(
            earnedPoints: score,
            epochStamp: Date(),
            arenaVariant: variant,
            volumeCount: volume
        )
        VaultKeeper.shared.preserveFossil(fossil)
    }

    // MARK: - Rotation Terminus Calculation

    static func calculateTerminus(totalStones: Int) -> Int {
        Int.random(in: 0..<totalStones)
    }

    static func forgeRotationCadence(totalStones: Int, terminusIndex: Int) -> [TimeInterval] {
        var cadenceSequence: [TimeInterval] = []
        let minRevolutions = 2
        let totalSteps = totalStones * minRevolutions + terminusIndex

        for stepIndex in 0..<totalSteps {
            let progress = Double(stepIndex) / Double(totalSteps)
            let interval = 0.05 + 0.35 * pow(progress, 2.5)
            cadenceSequence.append(interval)
        }
        return cadenceSequence
    }
}
