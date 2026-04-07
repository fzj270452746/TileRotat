//
//  PrismaticButton.swift
//  TileRotat
//

import UIKit

final class PrismaticButton: UIButton {

    private let spectrumLayer = CAGradientLayer()
    private var chromaSpectrum: [CGColor] = ChromaTheme.verdantSeaGradient

    init(inscription: String,
         spectrum: [CGColor] = ChromaTheme.verdantSeaGradient,
         magnitude: CGFloat = 18) {
        self.chromaSpectrum = spectrum
        super.init(frame: .zero)
        setTitle(inscription, for: .normal)
        titleLabel?.font = ChromaTheme.roundedMonarchFont(magnitude: magnitude, heft: .semibold)
        setTitleColor(.white, for: .normal)
        configureSpectrum()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureSpectrum()
    }

    private func configureSpectrum() {
        spectrumLayer.colors = chromaSpectrum
        spectrumLayer.startPoint = CGPoint(x: 0, y: 0.5)
        spectrumLayer.endPoint = CGPoint(x: 1, y: 0.5)
        spectrumLayer.cornerRadius = ChromaTheme.gemRadius
        layer.insertSublayer(spectrumLayer, at: 0)
        layer.cornerRadius = ChromaTheme.gemRadius
        ChromaTheme.applySilhouette(to: layer, blur: 8, drift: CGSize(width: 0, height: 3))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        spectrumLayer.frame = bounds
        spectrumLayer.cornerRadius = layer.cornerRadius
    }

    func transmuteSpectrum(_ newSpectrum: [CGColor]) {
        chromaSpectrum = newSpectrum
        spectrumLayer.colors = newSpectrum
    }

    // MARK: - Touch Feedback

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.9
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        UIView.animate(withDuration: 0.15, delay: 0, usingSpringWithDamping: 0.6,
                       initialSpringVelocity: 0.8, options: .allowUserInteraction) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        UIView.animate(withDuration: 0.15) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }
}
