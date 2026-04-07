//
//  VaultKeeper.swift
//  TileRotat
//

import Foundation

struct ScoreFossil: Codable {
    let earnedPoints: Int
    let epochStamp: Date
    let arenaVariant: String // "monoRing" or "dualRing"
    let volumeCount: Int
}

struct RoundChronicle: Codable {
    let epochStamp: Date
    let arenaVariant: String
    let volumeCount: Int
    let roundOrdinal: Int
    let earnedPoints: Int
    let isVictory: Bool
    let resultSummary: String // e.g. "Circle 5" or "Circle 3 + Bamboo 7"
    let wagerSummary: String  // e.g. "Suit: Circle, Odd" or "Big"
}

final class VaultKeeper {

    static let shared = VaultKeeper()

    private let archiveKey = "fossilizedScoreArchive"
    private let chronicleKey = "roundChronicleArchive"

    private init() {}

    func preserveFossil(_ fossil: ScoreFossil) {
        var collection = exhumeFossils()
        collection.append(fossil)
        collection.sort { $0.earnedPoints > $1.earnedPoints }
        if collection.count > 100 {
            collection = Array(collection.prefix(100))
        }
        if let encoded = try? JSONEncoder().encode(collection) {
            UserDefaults.standard.set(encoded, forKey: archiveKey)
        }
    }

    func exhumeFossils() -> [ScoreFossil] {
        guard let data = UserDefaults.standard.data(forKey: archiveKey),
              let decoded = try? JSONDecoder().decode([ScoreFossil].self, from: data) else {
            return []
        }
        return decoded
    }

    func exhumeFossils(forVariant variant: String) -> [ScoreFossil] {
        exhumeFossils().filter { $0.arenaVariant == variant }
    }

    func obliterateFossils() {
        UserDefaults.standard.removeObject(forKey: archiveKey)
    }

    func aggregatePinnacle() -> Int {
        exhumeFossils().first?.earnedPoints ?? 0
    }

    // MARK: - Round Chronicles

    func inscribeChronicle(_ chronicle: RoundChronicle) {
        var collection = recallChronicles()
        collection.insert(chronicle, at: 0)
        if collection.count > 200 {
            collection = Array(collection.prefix(200))
        }
        if let encoded = try? JSONEncoder().encode(collection) {
            UserDefaults.standard.set(encoded, forKey: chronicleKey)
        }
    }

    func recallChronicles() -> [RoundChronicle] {
        guard let data = UserDefaults.standard.data(forKey: chronicleKey),
              let decoded = try? JSONDecoder().decode([RoundChronicle].self, from: data) else {
            return []
        }
        return decoded
    }

    func recallChronicles(forVariant variant: String) -> [RoundChronicle] {
        recallChronicles().filter { $0.arenaVariant == variant }
    }

    func obliterateChronicles() {
        UserDefaults.standard.removeObject(forKey: chronicleKey)
    }
}
