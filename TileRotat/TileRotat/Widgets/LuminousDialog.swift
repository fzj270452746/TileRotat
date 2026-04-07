//
//  LuminousDialog.swift
//  TileRotat
//

import UIKit

final class LuminousDialog: UIView {

    private let canopyView = UIView()
    private let parchmentView = UIView()
    private let headlineLabel = UILabel()
    private let epistleLabel = UILabel()
    private let actionsStack = UIStackView()

    var onDismissalComplete: (() -> Void)?

    init(headline: String, epistle: String) {
        super.init(frame: .zero)
        headlineLabel.text = headline
        epistleLabel.text = epistle
        assembleLuminance()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func assembleLuminance() {
        // Canopy (background overlay)
        canopyView.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        canopyView.alpha = 0
        addSubview(canopyView)
        canopyView.translatesAutoresizingMaskIntoConstraints = false

        // Parchment (dialog card)
        parchmentView.backgroundColor = .white
        parchmentView.layer.cornerRadius = ChromaTheme.petalRadius
        ChromaTheme.applySilhouette(to: parchmentView.layer, blur: 20, opacity: 0.2)
        parchmentView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        parchmentView.alpha = 0
        addSubview(parchmentView)
        parchmentView.translatesAutoresizingMaskIntoConstraints = false

        // Headline
        headlineLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 22, heft: .bold)
        headlineLabel.textColor = ChromaTheme.obsidianInk
        headlineLabel.textAlignment = .center
        headlineLabel.numberOfLines = 0
        parchmentView.addSubview(headlineLabel)
        headlineLabel.translatesAutoresizingMaskIntoConstraints = false

        // Epistle (body text)
        epistleLabel.font = ChromaTheme.monarchFont(magnitude: 16, heft: .regular)
        epistleLabel.textColor = ChromaTheme.slateWhisper
        epistleLabel.textAlignment = .center
        epistleLabel.numberOfLines = 0
        parchmentView.addSubview(epistleLabel)
        epistleLabel.translatesAutoresizingMaskIntoConstraints = false

        // Actions stack
        actionsStack.axis = .horizontal
        actionsStack.spacing = 12
        actionsStack.distribution = .fillEqually
        parchmentView.addSubview(actionsStack)
        actionsStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            canopyView.topAnchor.constraint(equalTo: topAnchor),
            canopyView.bottomAnchor.constraint(equalTo: bottomAnchor),
            canopyView.leadingAnchor.constraint(equalTo: leadingAnchor),
            canopyView.trailingAnchor.constraint(equalTo: trailingAnchor),

            parchmentView.centerXAnchor.constraint(equalTo: centerXAnchor),
            parchmentView.centerYAnchor.constraint(equalTo: centerYAnchor),
            parchmentView.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.82),

            headlineLabel.topAnchor.constraint(equalTo: parchmentView.topAnchor, constant: 28),
            headlineLabel.leadingAnchor.constraint(equalTo: parchmentView.leadingAnchor, constant: 24),
            headlineLabel.trailingAnchor.constraint(equalTo: parchmentView.trailingAnchor, constant: -24),

            epistleLabel.topAnchor.constraint(equalTo: headlineLabel.bottomAnchor, constant: 12),
            epistleLabel.leadingAnchor.constraint(equalTo: parchmentView.leadingAnchor, constant: 24),
            epistleLabel.trailingAnchor.constraint(equalTo: parchmentView.trailingAnchor, constant: -24),

            actionsStack.topAnchor.constraint(equalTo: epistleLabel.bottomAnchor, constant: 24),
            actionsStack.leadingAnchor.constraint(equalTo: parchmentView.leadingAnchor, constant: 24),
            actionsStack.trailingAnchor.constraint(equalTo: parchmentView.trailingAnchor, constant: -24),
            actionsStack.bottomAnchor.constraint(equalTo: parchmentView.bottomAnchor, constant: -24),
            actionsStack.heightAnchor.constraint(equalToConstant: 48),
        ])

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(canopyTapped))
        canopyView.addGestureRecognizer(tapGesture)
    }

    func appendAction(inscription: String,
                      spectrum: [CGColor] = ChromaTheme.verdantSeaGradient,
                      handler: @escaping () -> Void) {
        let btn = PrismaticButton(inscription: inscription, spectrum: spectrum, magnitude: 15)
        btn.addAction(UIAction { [weak self] _ in
            handler()
            self?.concealLuminance()
        }, for: .touchUpInside)
        actionsStack.addArrangedSubview(btn)
    }

    func manifestLuminance(in parentView: UIView) {
        frame = parentView.bounds
        parentView.addSubview(self)

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8,
                       initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.canopyView.alpha = 1
            self.parchmentView.alpha = 1
            self.parchmentView.transform = .identity
        }
    }

    func concealLuminance() {
        UIView.animate(withDuration: 0.2, animations: {
            self.canopyView.alpha = 0
            self.parchmentView.alpha = 0
            self.parchmentView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            self.removeFromSuperview()
            self.onDismissalComplete?()
        }
    }

    @objc private func canopyTapped() {
        concealLuminance()
    }
}
