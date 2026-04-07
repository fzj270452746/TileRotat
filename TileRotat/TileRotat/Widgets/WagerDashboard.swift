//
//  WagerDashboard.swift
//  TileRotat
//

import UIKit

protocol WagerDashboardDelegate: AnyObject {
    func dashboardDidCommenceRotation()
    func dashboardDidUpdateWager()
}

final class WagerDashboard: UIView {

    weak var arbiterDelegate: WagerDashboardDelegate?

    private(set) var wagerBundle = MonoRingWagerBundle()
    private(set) var dualWager: DualRingWager?

    private let arenaVariant: ArenaVariant
    private let scoreLabel = UILabel()
    private let commenceButton: PrismaticButton
    private var suitButtons: [UIButton] = []
    private var parityButtons: [UIButton] = []
    private var numeralButtons: [UIButton] = []
    private var dualWagerButtons: [UIButton] = []
    private let containerStack = UIStackView()
    private let admonitionLabel = UILabel()

    var cumulativeScore: Int = 0 {
        didSet {
            scoreLabel.text = "Score: \(cumulativeScore)"
        }
    }

    var isInteractionFrozen: Bool = false {
        didSet {
            commenceButton.isEnabled = !isInteractionFrozen
            commenceButton.alpha = isInteractionFrozen ? 0.5 : 1.0
            containerStack.isUserInteractionEnabled = !isInteractionFrozen
        }
    }

    init(arenaVariant: ArenaVariant) {
        self.arenaVariant = arenaVariant
        self.commenceButton = PrismaticButton(inscription: "START", spectrum: ChromaTheme.goldenEmberGradient, magnitude: 18)
        super.init(frame: .zero)
        assembleDashboard()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func assembleDashboard() {
        backgroundColor = UIColor.white.withAlphaComponent(0.92)
        layer.cornerRadius = ChromaTheme.petalRadius
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        ChromaTheme.applySilhouette(to: layer, blur: 12, drift: CGSize(width: 0, height: -3), opacity: 0.1)

        containerStack.axis = .vertical
        containerStack.spacing = 10
        containerStack.alignment = .fill
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(containerStack)

        // Score label
        scoreLabel.text = "Score: 0"
        scoreLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 20, heft: .bold)
        scoreLabel.textColor = ChromaTheme.obsidianInk
        scoreLabel.textAlignment = .center
        containerStack.addArrangedSubview(scoreLabel)

        if arenaVariant == .monoRing {
            assembleMonoRingOptions()
        } else {
            assembleDualRingOptions()
        }

        // Admonition label (hidden by default, outside stack to avoid layout shifts)
        admonitionLabel.text = "Please select at least one option"
        admonitionLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 13, heft: .medium)
        admonitionLabel.textColor = ChromaTheme.coralEmber
        admonitionLabel.textAlignment = .center
        admonitionLabel.alpha = 0
        admonitionLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(admonitionLabel)

        // Commence (Spin) button
        commenceButton.addTarget(self, action: #selector(commenceTapped), for: .touchUpInside)
        containerStack.addArrangedSubview(commenceButton)
        commenceButton.heightAnchor.constraint(equalToConstant: 46).isActive = true

        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            containerStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            containerStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            containerStack.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor, constant: -8),

            admonitionLabel.bottomAnchor.constraint(equalTo: commenceButton.topAnchor, constant: -4),
            admonitionLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            admonitionLabel.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 16),
            admonitionLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -16),
        ])
    }

    // MARK: - Mono Ring Options

    private func assembleMonoRingOptions() {
        // Suit selection
        let suitLabel = createSectionLabel("Suit")
        containerStack.addArrangedSubview(suitLabel)

        let suitRow = UIStackView()
        suitRow.axis = .horizontal
        suitRow.spacing = 8
        suitRow.distribution = .fillEqually

        for suit in SigilSuit.allCases {
            let btn = createChipButton(title: suit.emblemTitle)
            btn.addAction(UIAction { [weak self] _ in
                self?.toggleSuitSelection(suit, button: btn)
            }, for: .touchUpInside)
            suitButtons.append(btn)
            suitRow.addArrangedSubview(btn)
        }
        containerStack.addArrangedSubview(suitRow)
        suitRow.heightAnchor.constraint(equalToConstant: 36).isActive = true

        // Parity selection
        let parityLabel = createSectionLabel("Odd / Even")
        containerStack.addArrangedSubview(parityLabel)

        let parityRow = UIStackView()
        parityRow.axis = .horizontal
        parityRow.spacing = 8
        parityRow.distribution = .fillEqually

        let oddBtn = createChipButton(title: "Odd")
        oddBtn.addAction(UIAction { [weak self] _ in
            self?.toggleParitySelection(true, button: oddBtn)
        }, for: .touchUpInside)
        parityButtons.append(oddBtn)

        let evenBtn = createChipButton(title: "Even")
        evenBtn.addAction(UIAction { [weak self] _ in
            self?.toggleParitySelection(false, button: evenBtn)
        }, for: .touchUpInside)
        parityButtons.append(evenBtn)

        parityRow.addArrangedSubview(oddBtn)
        parityRow.addArrangedSubview(evenBtn)
        containerStack.addArrangedSubview(parityRow)
        parityRow.heightAnchor.constraint(equalToConstant: 36).isActive = true

        // Numeral selection
        let numeralLabel = createSectionLabel("Value")
        containerStack.addArrangedSubview(numeralLabel)

        let numeralRow = UIStackView()
        numeralRow.axis = .horizontal
        numeralRow.spacing = 4
        numeralRow.distribution = .fillEqually

        for val in 1...9 {
            let btn = createChipButton(title: "\(val)")
            btn.tag = val
            btn.addAction(UIAction { [weak self] _ in
                self?.toggleNumeralSelection(val, button: btn)
            }, for: .touchUpInside)
            numeralButtons.append(btn)
            numeralRow.addArrangedSubview(btn)
        }
        containerStack.addArrangedSubview(numeralRow)
        numeralRow.heightAnchor.constraint(equalToConstant: 36).isActive = true
    }

    // MARK: - Dual Ring Options

    private func assembleDualRingOptions() {
        let optionLabel = createSectionLabel("Prediction")
        containerStack.addArrangedSubview(optionLabel)

        let optionRow = UIStackView()
        optionRow.axis = .horizontal
        optionRow.spacing = 8
        optionRow.distribution = .fillEqually

        for wager in DualRingWager.allCases {
            let pointsHint = wager == .twinEcho ? " (100)" : " (20)"
            let btn = createChipButton(title: wager.placard + pointsHint)
            btn.addAction(UIAction { [weak self] _ in
                self?.selectDualWager(wager, button: btn)
            }, for: .touchUpInside)
            dualWagerButtons.append(btn)
            optionRow.addArrangedSubview(btn)
        }
        containerStack.addArrangedSubview(optionRow)
        optionRow.heightAnchor.constraint(equalToConstant: 40).isActive = true
    }

    // MARK: - Selection Logic

    private func toggleSuitSelection(_ suit: SigilSuit, button: UIButton) {
        if wagerBundle.suitStake == suit {
            wagerBundle.suitStake = nil
            deselectChip(button)
        } else {
            wagerBundle.suitStake = suit
            suitButtons.forEach { deselectChip($0) }
            selectChip(button)
        }
        arbiterDelegate?.dashboardDidUpdateWager()
    }

    private func toggleParitySelection(_ isOdd: Bool, button: UIButton) {
        if wagerBundle.parityStake == isOdd {
            wagerBundle.parityStake = nil
            deselectChip(button)
        } else {
            wagerBundle.parityStake = isOdd
            parityButtons.forEach { deselectChip($0) }
            selectChip(button)
        }
        arbiterDelegate?.dashboardDidUpdateWager()
    }

    private func toggleNumeralSelection(_ value: Int, button: UIButton) {
        if wagerBundle.numeralStake == value {
            wagerBundle.numeralStake = nil
            deselectChip(button)
        } else {
            wagerBundle.numeralStake = value
            numeralButtons.forEach { deselectChip($0) }
            selectChip(button)
        }
        arbiterDelegate?.dashboardDidUpdateWager()
    }

    private func selectDualWager(_ wager: DualRingWager, button: UIButton) {
        if dualWager == wager {
            dualWager = nil
            deselectChip(button)
        } else {
            dualWager = wager
            dualWagerButtons.forEach { deselectChip($0) }
            selectChip(button)
        }
        arbiterDelegate?.dashboardDidUpdateWager()
    }

    // MARK: - Chip Styling

    private func createChipButton(title: String) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = ChromaTheme.roundedMonarchFont(magnitude: 13, heft: .medium)
        btn.setTitleColor(ChromaTheme.obsidianInk, for: .normal)
        btn.backgroundColor = UIColor(hex: "#F0F0F0")
        btn.layer.cornerRadius = ChromaTheme.dewRadius
        btn.layer.borderWidth = 1.5
        btn.layer.borderColor = UIColor.clear.cgColor
        return btn
    }

    private func selectChip(_ button: UIButton) {
        button.backgroundColor = ChromaTheme.ceruleanDepth.withAlphaComponent(0.15)
        button.layer.borderColor = ChromaTheme.ceruleanDepth.cgColor
        button.setTitleColor(ChromaTheme.ceruleanDepth, for: .normal)
    }

    private func deselectChip(_ button: UIButton) {
        button.backgroundColor = UIColor(hex: "#F0F0F0")
        button.layer.borderColor = UIColor.clear.cgColor
        button.setTitleColor(ChromaTheme.obsidianInk, for: .normal)
    }

    private func createSectionLabel(_ text: String) -> UILabel {
        let lbl = UILabel()
        lbl.text = text
        lbl.font = ChromaTheme.roundedMonarchFont(magnitude: 14, heft: .semibold)
        lbl.textColor = ChromaTheme.slateWhisper
        return lbl
    }

    // MARK: - Actions

    @objc private func commenceTapped() {
        if arenaVariant == .monoRing && !wagerBundle.hasAnyStake {
            flashAdmonition()
            shakeCommenceButton()
            return
        }
        if arenaVariant == .dualRing && dualWager == nil {
            flashAdmonition()
            shakeCommenceButton()
            return
        }
        dismissAdmonition()
        arbiterDelegate?.dashboardDidCommenceRotation()
    }

    private func flashAdmonition() {
        admonitionLabel.alpha = 1.0
        UIView.animate(withDuration: 2.5, delay: 0, options: .curveEaseIn) {
            self.admonitionLabel.alpha = 0
        }
    }

    private func dismissAdmonition() {
        admonitionLabel.alpha = 0
    }

    private func shakeCommenceButton() {
        let shakeAnim = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shakeAnim.timingFunction = CAMediaTimingFunction(name: .linear)
        shakeAnim.duration = 0.4
        shakeAnim.values = [-8, 8, -6, 6, -3, 3, 0]
        commenceButton.layer.add(shakeAnim, forKey: "shake")
    }

    func resetWagerSelections() {
        wagerBundle = MonoRingWagerBundle()
        dualWager = nil
        suitButtons.forEach { deselectChip($0) }
        parityButtons.forEach { deselectChip($0) }
        numeralButtons.forEach { deselectChip($0) }
        dualWagerButtons.forEach { deselectChip($0) }
    }
}
