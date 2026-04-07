//
//  ChronicleScreen.swift
//  TileRotat
//

import UIKit

final class ChronicleScreen: UIViewController {

    private let gradientBackdrop = CAGradientLayer()
    private let headlineLabel = UILabel()
    private let retreatButton = UIButton(type: .system)
    private let segmentControl = UISegmentedControl(items: ["All", "Single", "Two Circles"])
    private let scrollView = UIScrollView()
    private let chronicleStack = UIStackView()
    private let emptyLabel = UILabel()

    private var currentFilter: String? = nil

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleChroniclePanorama()
        refreshChronicleDisplay()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    private func assembleChroniclePanorama() {
        gradientBackdrop.colors = [
            UIColor(hex: "#E8F8F5").cgColor,
            UIColor(hex: "#EBF5FB").cgColor,
            UIColor(hex: "#FCF3CF").cgColor
        ]
        gradientBackdrop.locations = [0, 0.5, 1]
        gradientBackdrop.startPoint = CGPoint(x: 0.5, y: 0)
        gradientBackdrop.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        retreatButton.setTitle("< Back", for: .normal)
        retreatButton.titleLabel?.font = ChromaTheme.roundedMonarchFont(magnitude: 17, heft: .medium)
        retreatButton.setTitleColor(ChromaTheme.sapphireGlow, for: .normal)
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)

        headlineLabel.text = "Game Records"
        headlineLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 28, heft: .bold)
        headlineLabel.textColor = ChromaTheme.obsidianInk
        headlineLabel.textAlignment = .center

        segmentControl.selectedSegmentIndex = 0
        segmentControl.addTarget(self, action: #selector(filterAltered(_:)), for: .valueChanged)

        chronicleStack.axis = .vertical
        chronicleStack.spacing = 10

        scrollView.showsVerticalScrollIndicator = true
        scrollView.addSubview(chronicleStack)
        chronicleStack.translatesAutoresizingMaskIntoConstraints = false

        emptyLabel.text = "No records yet.\nPlay a game to see your history!"
        emptyLabel.font = ChromaTheme.monarchFont(magnitude: 15, heft: .regular)
        emptyLabel.textColor = ChromaTheme.slateWhisper
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.isHidden = true

        [retreatButton, headlineLabel, segmentControl, scrollView, emptyLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            retreatButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            retreatButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            headlineLabel.topAnchor.constraint(equalTo: retreatButton.bottomAnchor, constant: 16),
            headlineLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            segmentControl.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 20),
            segmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            segmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),

            scrollView.topAnchor.constraint(equalTo: segmentControl.bottomAnchor, constant: 16),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            chronicleStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            chronicleStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            chronicleStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            chronicleStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            chronicleStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 40),
        ])
    }

    private func refreshChronicleDisplay() {
        chronicleStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let chronicles: [RoundChronicle]
        if let filter = currentFilter {
            chronicles = VaultKeeper.shared.recallChronicles(forVariant: filter)
        } else {
            chronicles = VaultKeeper.shared.recallChronicles()
        }

        emptyLabel.isHidden = !chronicles.isEmpty

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short

        for chronicle in chronicles.prefix(100) {
            let card = createChronicleCard(chronicle: chronicle, formatter: dateFormatter)
            chronicleStack.addArrangedSubview(card)
        }
    }

    private func createChronicleCard(chronicle: RoundChronicle, formatter: DateFormatter) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.88)
        card.layer.cornerRadius = ChromaTheme.dewRadius
        ChromaTheme.applySilhouette(to: card.layer, blur: 4, opacity: 0.08)

        // Left: victory indicator
        let statusDot = UIView()
        statusDot.backgroundColor = chronicle.isVictory ? ChromaTheme.jadeVerdigris : ChromaTheme.coralEmber
        statusDot.layer.cornerRadius = 5

        // Mode + Round
        let modeName = chronicle.arenaVariant == "monoRing" ? "Single" : "Two Circles"
        let headerLabel = UILabel()
        headerLabel.text = "\(modeName) · Round \(chronicle.roundOrdinal) · \(chronicle.volumeCount) tiles"
        headerLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 13, heft: .semibold)
        headerLabel.textColor = ChromaTheme.obsidianInk

        // Result
        let resultLabel = UILabel()
        resultLabel.text = "Result: \(chronicle.resultSummary)"
        resultLabel.font = ChromaTheme.monarchFont(magnitude: 13, heft: .regular)
        resultLabel.textColor = UIColor(hex: "#4A4A4A")

        // Wager
        let wagerLabel = UILabel()
        wagerLabel.text = "Wager: \(chronicle.wagerSummary)"
        wagerLabel.font = ChromaTheme.monarchFont(magnitude: 12, heft: .regular)
        wagerLabel.textColor = ChromaTheme.slateWhisper

        // Score
        let scoreLabel = UILabel()
        if chronicle.isVictory {
            scoreLabel.text = "+\(chronicle.earnedPoints) pts"
            scoreLabel.textColor = ChromaTheme.jadeVerdigris
        } else {
            scoreLabel.text = "0 pts"
            scoreLabel.textColor = ChromaTheme.slateWhisper
        }
        scoreLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 16, heft: .bold)
        scoreLabel.textAlignment = .right

        // Date
        let dateLabel = UILabel()
        dateLabel.text = formatter.string(from: chronicle.epochStamp)
        dateLabel.font = ChromaTheme.monarchFont(magnitude: 11, heft: .regular)
        dateLabel.textColor = ChromaTheme.slateWhisper
        dateLabel.textAlignment = .right

        [statusDot, headerLabel, resultLabel, wagerLabel, scoreLabel, dateLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview($0)
        }

        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(equalToConstant: 82),

            statusDot.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 12),
            statusDot.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            statusDot.widthAnchor.constraint(equalToConstant: 10),
            statusDot.heightAnchor.constraint(equalToConstant: 10),

            headerLabel.leadingAnchor.constraint(equalTo: statusDot.trailingAnchor, constant: 10),
            headerLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 10),
            headerLabel.trailingAnchor.constraint(lessThanOrEqualTo: scoreLabel.leadingAnchor, constant: -8),

            resultLabel.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),
            resultLabel.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 4),
            resultLabel.trailingAnchor.constraint(lessThanOrEqualTo: scoreLabel.leadingAnchor, constant: -8),

            wagerLabel.leadingAnchor.constraint(equalTo: headerLabel.leadingAnchor),
            wagerLabel.topAnchor.constraint(equalTo: resultLabel.bottomAnchor, constant: 2),

            scoreLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            scoreLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),

            dateLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -12),
            dateLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -10),
        ])

        return card
    }

    @objc private func retreatTapped() {
        NavigationHarbor.shared.retreatToPrevious()
    }

    @objc private func filterAltered(_ sender: UISegmentedControl) {
        switch sender.selectedSegmentIndex {
        case 0: currentFilter = nil
        case 1: currentFilter = "monoRing"
        case 2: currentFilter = "dualRing"
        default: currentFilter = nil
        }
        refreshChronicleDisplay()
    }
}
