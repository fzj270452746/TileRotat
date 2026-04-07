//
//  VolumePicker.swift
//  TileRotat
//

import UIKit

enum ArenaVariant: String {
    case monoRing = "monoRing"
    case dualRing = "dualRing"

    var availableVolumes: [Int] {
        switch self {
        case .monoRing: return [8, 10, 12, 16]
        case .dualRing: return [8, 10, 12]
        }
    }

    var bannerTitle: String {
        switch self {
        case .monoRing: return "Single Circle"
        case .dualRing: return "Two Circles"
        }
    }
}

final class VolumePicker: UIViewController {

    private let arenaVariant: ArenaVariant
    private let gradientBackdrop = CAGradientLayer()
    private let headlineLabel = UILabel()
    private let instructionLabel = UILabel()
    private let retreatButton = UIButton(type: .system)

    init(arenaVariant: ArenaVariant) {
        self.arenaVariant = arenaVariant
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleVolumePanorama()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }

    private func assembleVolumePanorama() {
        // Background
        gradientBackdrop.colors = [
            UIColor(hex: "#EBF5FB").cgColor,
            UIColor(hex: "#D5F5E3").cgColor,
            UIColor(hex: "#FCF3CF").cgColor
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

        // Headline
        headlineLabel.text = arenaVariant.bannerTitle
        headlineLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 28, heft: .bold)
        headlineLabel.textColor = ChromaTheme.obsidianInk
        headlineLabel.textAlignment = .center

        // Instruction
        instructionLabel.text = "Choose tile count"
        instructionLabel.font = ChromaTheme.monarchFont(magnitude: 16, heft: .regular)
        instructionLabel.textColor = ChromaTheme.slateWhisper
        instructionLabel.textAlignment = .center

        // Volume buttons
        let spectrumSet: [[CGColor]] = [
            ChromaTheme.verdantSeaGradient,
            ChromaTheme.twilightOrchidGradient,
            ChromaTheme.sunriseBlushGradient,
            ChromaTheme.goldenEmberGradient
        ]

        var volumeButtons: [PrismaticButton] = []
        for (index, volume) in arenaVariant.availableVolumes.enumerated() {
            let spectrum = spectrumSet[index % spectrumSet.count]
            let btn = PrismaticButton(inscription: "\(volume) Tiles", spectrum: spectrum, magnitude: 20)
            btn.tag = volume
            btn.addTarget(self, action: #selector(volumeChosen(_:)), for: .touchUpInside)
            volumeButtons.append(btn)
        }

        let pillar = UIStackView(arrangedSubviews: volumeButtons)
        pillar.axis = .vertical
        pillar.spacing = 16
        pillar.distribution = .fillEqually

        [retreatButton, headlineLabel, instructionLabel, pillar].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        let buttonHeight: CGFloat = ProportionKit.calibrate(54)

        NSLayoutConstraint.activate([
            retreatButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            retreatButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),

            headlineLabel.topAnchor.constraint(equalTo: retreatButton.bottomAnchor, constant: ProportionKit.calibrate(40)),
            headlineLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            instructionLabel.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 12),
            instructionLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            pillar.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: ProportionKit.calibrate(40)),
            pillar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 50),
            pillar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -50),
        ])

        for btn in volumeButtons {
            btn.heightAnchor.constraint(equalToConstant: buttonHeight).isActive = true
        }
    }

    @objc private func retreatTapped() {
        NavigationHarbor.shared.retreatToPrevious()
    }

    @objc private func volumeChosen(_ sender: UIButton) {
        let volume = sender.tag
        let arena = ArenaScreen(arenaVariant: arenaVariant, stoneVolume: volume)
        NavigationHarbor.shared.voyageTo(arena)
    }
}
