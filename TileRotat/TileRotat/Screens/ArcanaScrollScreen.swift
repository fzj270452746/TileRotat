//
//  ArcanaScrollScreen.swift
//  TileRotat
//

import UIKit

final class ArcanaScrollScreen: UIViewController {

    private let gradientBackdrop = CAGradientLayer()
    private let retreatButton = UIButton(type: .system)
    private let headlineLabel = UILabel()
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleArcanaPanorama()
        inscribeWisdom()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    // MARK: - Layout

    private func assembleArcanaPanorama() {
        gradientBackdrop.colors = [
            UIColor(hex: "#EBF5FB").cgColor,
            UIColor(hex: "#E8F8F5").cgColor,
            UIColor(hex: "#F5EEF8").cgColor
        ]
        gradientBackdrop.locations = [0, 0.5, 1]
        gradientBackdrop.startPoint = CGPoint(x: 0.5, y: 0)
        gradientBackdrop.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        retreatButton.setTitle("< Back", for: .normal)
        retreatButton.titleLabel?.font = ChromaTheme.roundedMonarchFont(magnitude: 17, heft: .medium)
        retreatButton.setTitleColor(ChromaTheme.sapphireGlow, for: .normal)
        retreatButton.addTarget(self, action: #selector(retreatTapped), for: .touchUpInside)

        headlineLabel.text = "How to Play"
        headlineLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 28, heft: .bold)
        headlineLabel.textColor = ChromaTheme.obsidianInk
        headlineLabel.textAlignment = .center

        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.alignment = .fill

        scrollView.showsVerticalScrollIndicator = false
        scrollView.addSubview(contentStack)
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        [retreatButton, headlineLabel, scrollView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        NSLayoutConstraint.activate([
            retreatButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            retreatButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            headlineLabel.topAnchor.constraint(equalTo: retreatButton.bottomAnchor, constant: 16),
            headlineLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            scrollView.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 20),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -20),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
        ])
    }

    // MARK: - Content

    private func inscribeWisdom() {
        // Overview
        appendSection(
            icon: "🀄",
            title: "Overview",
            body: "Mahjong Tile Rotation is a Mahjong-themed fortune game. Tiles are arranged in a circle and spin like a roulette wheel. Place your prediction before each spin and earn points when you guess correctly!"
        )

        // Tile Types
        appendSection(
            icon: "🎴",
            title: "Mahjong Tiles",
            body: "There are 27 unique tiles across 3 suits:\n\n"
                + "  Circle (1-9)\n"
                + "  Character (1-9)\n"
                + "  Bamboo (1-9)\n\n"
                + "Each tile has a suit and a numeral value from 1 to 9."
        )

        // Single Circle Mode
        appendSection(
            icon: "🔵",
            title: "Single Circle Mode",
            body: "Tiles are arranged in one circular ring. Before spinning, you can wager on up to 3 categories:\n\n"
                + "  Suit - Predict which suit the tile will be (Circle, Character, or Bamboo)\n\n"
                + "  Odd / Even - Predict whether the tile's value will be odd or even\n\n"
                + "  Value - Predict the exact numeral (1-9)\n\n"
                + "You must select at least one option to spin. You can combine multiple wagers for higher rewards."
        )

        // Single Circle Scoring
        appendSection(
            icon: "💰",
            title: "Single Circle Scoring",
            body: "All selected wagers must match to win. The more categories you wager on, the higher the reward:\n\n"
                + "  1 category correct → 10 pts\n"
                + "  2 categories correct → 20 pts\n"
                + "  3 categories correct → 50 pts\n\n"
                + "If any single wager is wrong, you earn 0 points for that round."
        )

        // Two Circles Mode
        appendSection(
            icon: "🔴",
            title: "Two Circles Mode",
            body: "Two rings of identical tiles spin independently at different speeds. After both rings stop, the top ring result and bottom ring result are compared.\n\n"
                + "Before spinning, choose one prediction:"
        )

        // Two Circles Options
        appendSection(
            icon: "🎯",
            title: "Two Circles Predictions",
            body: "  Big - The sum of both tiles' values > 9 → 20 pts\n\n"
                + "  Small - The sum of both tiles' values ≤ 9 → 20 pts\n\n"
                + "  Pair - Both tiles have the same suit AND same value → 100 pts\n\n"
                + "Pair is rare but pays a huge bonus!"
        )

        // Tile Count
        appendSection(
            icon: "⚙️",
            title: "Tile Count",
            body: "Before each game, choose how many tiles appear on the ring:\n\n"
                + "  Single Circle: 8, 10, 12, or 16 tiles\n"
                + "  Two Circles: 8, 10, or 12 tiles\n\n"
                + "More tiles means a longer spin and more variety."
        )

        // Tips
        appendSection(
            icon: "💡",
            title: "Tips",
            body: "  Your cumulative score is saved when you exit the game.\n\n"
                + "  The leaderboard tracks your best scores across all modes.\n\n"
                + "  In Single Circle, wagering on fewer categories is safer but pays less.\n\n"
                + "  In Two Circles, Pair is very difficult to hit but offers 5x the reward of Big/Small."
        )
    }

    private func appendSection(icon: String, title: String, body: String) {
        let card = UIView()
        card.backgroundColor = UIColor.white.withAlphaComponent(0.88)
        card.layer.cornerRadius = ChromaTheme.gemRadius
        ChromaTheme.applySilhouette(to: card.layer, blur: 6, drift: CGSize(width: 0, height: 2), opacity: 0.08)

        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = .systemFont(ofSize: 28)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 18, heft: .bold)
        titleLabel.textColor = ChromaTheme.obsidianInk

        let headerStack = UIStackView(arrangedSubviews: [iconLabel, titleLabel])
        headerStack.axis = .horizontal
        headerStack.spacing = 10
        headerStack.alignment = .center

        let bodyLabel = UILabel()
        bodyLabel.text = body
        bodyLabel.font = ChromaTheme.monarchFont(magnitude: 14, heft: .regular)
        bodyLabel.textColor = UIColor(hex: "#4A4A4A")
        bodyLabel.numberOfLines = 0
        bodyLabel.lineBreakMode = .byWordWrapping

        let vStack = UIStackView(arrangedSubviews: [headerStack, bodyLabel])
        vStack.axis = .vertical
        vStack.spacing = 10
        vStack.translatesAutoresizingMaskIntoConstraints = false

        card.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            vStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            vStack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            vStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
        ])

        contentStack.addArrangedSubview(card)
    }

    @objc private func retreatTapped() {
        NavigationHarbor.shared.retreatToPrevious()
    }
}
