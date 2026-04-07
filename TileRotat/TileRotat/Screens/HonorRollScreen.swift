//
//  HonorRollScreen.swift
//  TileRotat
//

import UIKit

final class HonorRollScreen: UIViewController {

    private let gradientBackdrop = CAGradientLayer()
    private let headlineLabel = UILabel()
    private let retreatButton = UIButton(type: .system)
    private let segmentControl = UISegmentedControl(items: ["All", "Single", "Two Circles"])
    private let scrollView = UIScrollView()
    private let fossilStack = UIStackView()
    private let emptyLabel = UILabel()

    private var currentFilter: String? = nil

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleHonorPanorama()
        refreshFossilDisplay()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    private func assembleHonorPanorama() {
        gradientBackdrop.colors = [
            UIColor(hex: "#FCF3CF").cgColor,
            UIColor(hex: "#FADBD8").cgColor,
            UIColor(hex: "#EBF5FB").cgColor
        ]
        gradientBackdrop.locations = [0, 0.5, 1]
        gradientBackdrop.startPoint = CGPoint(x: 0.5, y: 0)
        gradientBackdrop.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        // Back button
        retreatButton.setTitle("< Back", for: .normal)
        retreatButton.titleLabel?.font = ChromaTheme.roundedMonarchFont(magnitude: 17, heft: .medium)
        retreatButton.setTitleColor(ChromaTheme.sapphireGlow, for: .normal)
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)

        headlineLabel.text = "Leaderboard"
        headlineLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 28, heft: .bold)
        headlineLabel.textColor = ChromaTheme.obsidianInk
        headlineLabel.textAlignment = .center

        segmentControl.selectedSegmentIndex = 0
        segmentControl.addTarget(self, action: #selector(filterAltered(_:)), for: .valueChanged)

        fossilStack.axis = .vertical
        fossilStack.spacing = 10

        scrollView.addSubview(fossilStack)
        fossilStack.translatesAutoresizingMaskIntoConstraints = false

        emptyLabel.text = "No scores yet.\nPlay a game to get started!"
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

            fossilStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            fossilStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            fossilStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            fossilStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            fossilStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: 40),
        ])
    }

    private func refreshFossilDisplay() {
        fossilStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let fossils: [ScoreFossil]
        if let filter = currentFilter {
            fossils = VaultKeeper.shared.exhumeFossils(forVariant: filter)
        } else {
            fossils = VaultKeeper.shared.exhumeFossils()
        }

        emptyLabel.isHidden = !fossils.isEmpty

        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .short
        dateFormatter.timeStyle = .short

        for (index, fossil) in fossils.prefix(50).enumerated() {
            let card = createFossilCard(rank: index + 1, fossil: fossil, formatter: dateFormatter)
            fossilStack.addArrangedSubview(card)
        }
    }

    private func createFossilCard(rank: Int, fossil: ScoreFossil, formatter: DateFormatter) -> UIView {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.85)
        card.layer.cornerRadius = ChromaTheme.dewRadius
        ChromaTheme.applySilhouette(to: card.layer, blur: 4, opacity: 0.08)

        let rankLabel = UILabel()
        rankLabel.text = "#\(rank)"
        rankLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 16, heft: .bold)
        rankLabel.textColor = rank <= 3 ? ChromaTheme.honeyAmber : ChromaTheme.slateWhisper

        let scoreLabel = UILabel()
        scoreLabel.text = "\(fossil.earnedPoints) pts"
        scoreLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 18, heft: .bold)
        scoreLabel.textColor = ChromaTheme.obsidianInk

        let modeLabel = UILabel()
        let modeName = fossil.arenaVariant == "monoRing" ? "Single" : "Two Circles"
        modeLabel.text = "\(modeName) · \(fossil.volumeCount) tiles"
        modeLabel.font = ChromaTheme.monarchFont(magnitude: 13, heft: .regular)
        modeLabel.textColor = ChromaTheme.slateWhisper

        let dateLabel = UILabel()
        dateLabel.text = formatter.string(from: fossil.epochStamp)
        dateLabel.font = ChromaTheme.monarchFont(magnitude: 12, heft: .regular)
        dateLabel.textColor = ChromaTheme.slateWhisper
        dateLabel.textAlignment = .right

        [rankLabel, scoreLabel, modeLabel, dateLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview($0)
        }

        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(equalToConstant: 60),

            rankLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            rankLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            rankLabel.widthAnchor.constraint(equalToConstant: 36),

            scoreLabel.leadingAnchor.constraint(equalTo: rankLabel.trailingAnchor, constant: 8),
            scoreLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),

            modeLabel.leadingAnchor.constraint(equalTo: scoreLabel.leadingAnchor),
            modeLabel.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 2),

            dateLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            dateLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor),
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
        refreshFossilDisplay()
    }
}
