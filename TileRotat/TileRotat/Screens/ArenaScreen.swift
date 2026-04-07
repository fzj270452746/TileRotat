//
//  ArenaScreen.swift
//  TileRotat
//

import UIKit
import SpriteKit

final class ArenaScreen: UIViewController {

    private let arenaVariant: ArenaVariant
    private let stoneVolume: Int

    private let skylineView = SKView()
    private let wagerDashboard: WagerDashboard
    private let retreatButton = UIButton(type: .system)
    private let gradientBackdrop = CAGradientLayer()
    private let roundLabel = UILabel()

    private var monoRingScene: MonoRingSprint?
    private var dualRingScene: DualRingSprint?
    private var cumulativeScore: Int = 0
    private var currentRound: Int = 1

    init(arenaVariant: ArenaVariant, stoneVolume: Int) {
        self.arenaVariant = arenaVariant
        self.stoneVolume = stoneVolume
        self.wagerDashboard = WagerDashboard(arenaVariant: arenaVariant)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleArenaPanorama()
        igniteSkylineScene()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    // MARK: - Setup

    private func assembleArenaPanorama() {
        // Background gradient
        gradientBackdrop.colors = [
            UIColor(hex: "#E8F8F5").cgColor,
            UIColor(hex: "#EBF5FB").cgColor,
            UIColor(hex: "#F5EEF8").cgColor
        ]
        gradientBackdrop.locations = [0, 0.5, 1]
        gradientBackdrop.startPoint = CGPoint(x: 0.5, y: 0)
        gradientBackdrop.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        // Back button
        retreatButton.setTitle("< Exit", for: .normal)
        retreatButton.titleLabel?.font = ChromaTheme.roundedMonarchFont(magnitude: 17, heft: .medium)
        retreatButton.setTitleColor(ChromaTheme.sapphireGlow, for: .normal)
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)

        // Round label
        roundLabel.text = "Round \(currentRound)"
        roundLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 16, heft: .semibold)
        roundLabel.textColor = ChromaTheme.obsidianInk
        roundLabel.textAlignment = .center

        // SKView
        skylineView.backgroundColor = .clear
        skylineView.allowsTransparency = true

        // Wager Dashboard
        wagerDashboard.arbiterDelegate = self

        [retreatButton, roundLabel, skylineView, wagerDashboard].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        let dashboardHeight: CGFloat = arenaVariant == .monoRing ?
            ProportionKit.calibrate(320) : ProportionKit.calibrate(200)

        NSLayoutConstraint.activate([
            retreatButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            retreatButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            roundLabel.centerYAnchor.constraint(equalTo: retreatButton.centerYAnchor),
            roundLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            skylineView.topAnchor.constraint(equalTo: retreatButton.bottomAnchor, constant: 8),
            skylineView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            skylineView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            skylineView.bottomAnchor.constraint(equalTo: wagerDashboard.topAnchor),

            wagerDashboard.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            wagerDashboard.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            wagerDashboard.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            wagerDashboard.heightAnchor.constraint(equalToConstant: dashboardHeight),
        ])
    }

    private func igniteSkylineScene() {
        // Use layoutIfNeeded to get the actual frame
        view.layoutIfNeeded()

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let sceneSize = self.skylineView.bounds.size
            guard sceneSize.width > 0 && sceneSize.height > 0 else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.igniteSkylineScene()
                }
                return
            }

            if self.arenaVariant == .monoRing {
                let scene = MonoRingSprint(volume: self.stoneVolume, size: sceneSize)
                scene.sprintDelegate = self
                self.monoRingScene = scene
                self.skylineView.presentScene(scene)
            } else {
                let scene = DualRingSprint(volume: self.stoneVolume, size: sceneSize)
                scene.sprintDelegate = self
                self.dualRingScene = scene
                self.skylineView.presentScene(scene)
            }
        }
    }

    // MARK: - Result Handling

    private func presentVerdictDialog(headline: String, epistle: String, score: Int) {
        let dialog = LuminousDialog(headline: headline, epistle: epistle)

        dialog.appendAction(inscription: "Next Round", spectrum: ChromaTheme.verdantSeaGradient) { [weak self] in
            self?.commenceNextRound()
        }

        dialog.appendAction(inscription: "Exit", spectrum: ChromaTheme.sunriseBlushGradient) { [weak self] in
            self?.retreatTapped()
        }

        dialog.manifestLuminance(in: self.view)
    }

    private func commenceNextRound() {
        currentRound += 1
        roundLabel.text = "Round \(currentRound)"
        wagerDashboard.resetWagerSelections()
        wagerDashboard.isInteractionFrozen = false

        if arenaVariant == .monoRing {
            monoRingScene?.resetForNewRound()
        } else {
            dualRingScene?.resetForNewRound()
        }
    }

    @objc private func retreatTapped() {
        // Save cumulative score
        if cumulativeScore > 0 {
            OrchidPivot.enshrineFossil(
                score: cumulativeScore,
                variant: arenaVariant.rawValue,
                volume: stoneVolume
            )
        }
        NavigationHarbor.shared.retreatToPrevious()
    }
}

// MARK: - WagerDashboardDelegate

extension ArenaScreen: WagerDashboardDelegate {
    func dashboardDidCommenceRotation() {
        wagerDashboard.isInteractionFrozen = true

        if arenaVariant == .monoRing {
            monoRingScene?.igniteRotation(withBundle: wagerDashboard.wagerBundle)
        } else if let wager = wagerDashboard.dualWager {
            dualRingScene?.igniteRotation(withWager: wager)
        }
    }

    func dashboardDidUpdateWager() {
        // No-op for now; could add preview logic
    }
}

// MARK: - MonoRingSprintDelegate

extension ArenaScreen: MonoRingSprintDelegate {
    func monoRingDidConcludeRound(score: Int, resultStone: FacetStone, isVictory: Bool) {
        cumulativeScore += score
        wagerDashboard.cumulativeScore = cumulativeScore

        let suitName = resultStone.sigil.emblemTitle
        let resultSummary = "\(suitName) \(resultStone.numeral)"

        // Build wager summary
        let bundle = wagerDashboard.wagerBundle
        var wagerParts: [String] = []
        if let suit = bundle.suitStake { wagerParts.append(suit.emblemTitle) }
        if let parity = bundle.parityStake { wagerParts.append(parity ? "Odd" : "Even") }
        if let num = bundle.numeralStake { wagerParts.append("Value \(num)") }
        let wagerSummary = wagerParts.joined(separator: ", ")

        let chronicle = RoundChronicle(
            epochStamp: Date(),
            arenaVariant: arenaVariant.rawValue,
            volumeCount: stoneVolume,
            roundOrdinal: currentRound,
            earnedPoints: score,
            isVictory: isVictory,
            resultSummary: resultSummary,
            wagerSummary: wagerSummary
        )
        VaultKeeper.shared.inscribeChronicle(chronicle)

        let headline = isVictory ? "Victory!" : "No Match"
        let epistle: String
        if isVictory {
            epistle = "Result: \(resultSummary)\nYou earned +\(score) points!\nTotal: \(cumulativeScore)"
        } else {
            epistle = "Result: \(resultSummary)\nBetter luck next time!\nTotal: \(cumulativeScore)"
        }

        presentVerdictDialog(headline: headline, epistle: epistle, score: score)
    }
}

// MARK: - DualRingSprintDelegate

extension ArenaScreen: DualRingSprintDelegate {
    func dualRingDidConcludeRound(score: Int, topStone: FacetStone, bottomStone: FacetStone, isVictory: Bool) {
        cumulativeScore += score
        wagerDashboard.cumulativeScore = cumulativeScore

        let topName = "\(topStone.sigil.emblemTitle) \(topStone.numeral)"
        let bottomName = "\(bottomStone.sigil.emblemTitle) \(bottomStone.numeral)"
        let sum = topStone.numeral + bottomStone.numeral
        let resultSummary = "\(topName) + \(bottomName) = \(sum)"
        let wagerSummary = wagerDashboard.dualWager?.placard ?? ""

        let chronicle = RoundChronicle(
            epochStamp: Date(),
            arenaVariant: arenaVariant.rawValue,
            volumeCount: stoneVolume,
            roundOrdinal: currentRound,
            earnedPoints: score,
            isVictory: isVictory,
            resultSummary: resultSummary,
            wagerSummary: wagerSummary
        )
        VaultKeeper.shared.inscribeChronicle(chronicle)

        let headline = isVictory ? "Victory!" : "No Match"
        let epistle: String
        if isVictory {
            epistle = "Top: \(topName) | Bottom: \(bottomName)\nSum: \(sum)\nYou earned +\(score) points!\nTotal: \(cumulativeScore)"
        } else {
            epistle = "Top: \(topName) | Bottom: \(bottomName)\nSum: \(sum)\nBetter luck next time!\nTotal: \(cumulativeScore)"
        }

        presentVerdictDialog(headline: headline, epistle: epistle, score: score)
    }
}
