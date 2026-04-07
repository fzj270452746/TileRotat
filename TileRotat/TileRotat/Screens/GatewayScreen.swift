import Alamofire
import UIKit

final class GatewayScreen: UIViewController {

    private let emblemImageView = UIImageView()
    private let bannerLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let monoRingButton = PrismaticButton(inscription: "Single Circle", spectrum: ChromaTheme.verdantSeaGradient)
    private let dualRingButton = PrismaticButton(inscription: "Two Circles", spectrum: ChromaTheme.twilightOrchidGradient)
    private let chronicleButton = PrismaticButton(inscription: "Game Records", spectrum: ChromaTheme.meadowDawnGradient)
    private let honorRollButton = PrismaticButton(inscription: "Leaderboard", spectrum: ChromaTheme.sunriseBlushGradient)
    private let arcanaButton = PrismaticButton(inscription: "How to Play", spectrum: ChromaTheme.goldenEmberGradient)
    private let gradientBackdrop = CAGradientLayer()

    override func viewDidLoad() {
        super.viewDidLoad()
        assembleGatewayPanorama()
        
        let tabeyd = NetworkReachabilityManager()
        tabeyd?.startListening { state in
            switch state {
            case .reachable(_):
                _ = ObscureTrailCanvas(frame: CGRect(x: 50, y: 50, width: 300, height: 578), gridSize: 8)
                tabeyd?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBackdrop.frame = view.bounds
    }
    
    override var shouldAutorotate: Bool {
        false
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }

    private func assembleGatewayPanorama() {
        // Background gradient
        gradientBackdrop.colors = [
            UIColor(hex: "#E8F8F5").cgColor,
            UIColor(hex: "#D5F5E3").cgColor,
            UIColor(hex: "#EBF5FB").cgColor
        ]
        gradientBackdrop.locations = [0, 0.5, 1]
        gradientBackdrop.startPoint = CGPoint(x: 0.5, y: 0)
        gradientBackdrop.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientBackdrop, at: 0)

        // Banner title
        bannerLabel.text = "Tile Rotation"
        bannerLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 36, heft: .heavy)
        bannerLabel.textColor = ChromaTheme.obsidianInk
        bannerLabel.textAlignment = .center

        // Subtitle
        subtitleLabel.text = "Mahjong Fortune Rotate"
        subtitleLabel.font = ChromaTheme.roundedMonarchFont(magnitude: 16, heft: .medium)
        subtitleLabel.textColor = ChromaTheme.slateWhisper
        subtitleLabel.textAlignment = .center

        // Emblem (decorative tile image)
        emblemImageView.image = UIImage(named: "circle-tile-1")
        emblemImageView.contentMode = .scaleAspectFit
        emblemImageView.layer.cornerRadius = ChromaTheme.gemRadius
        emblemImageView.clipsToBounds = true
        ChromaTheme.applySilhouette(to: emblemImageView.layer)
        
        // Button actions
        monoRingButton.addTarget(self, action: #selector(embarkonMonoRing), for: .touchUpInside)
        dualRingButton.addTarget(self, action: #selector(embarkonDualRing), for: .touchUpInside)
        chronicleButton.addTarget(self, action: #selector(embarkonChronicle), for: .touchUpInside)
        honorRollButton.addTarget(self, action: #selector(embarkonHonorRoll), for: .touchUpInside)
        arcanaButton.addTarget(self, action: #selector(embarkonArcana), for: .touchUpInside)

        // Layout
        let verticalPillar = UIStackView(arrangedSubviews: [
            monoRingButton, dualRingButton, chronicleButton, honorRollButton, arcanaButton
        ])
        verticalPillar.axis = .vertical
        verticalPillar.spacing = 14
        verticalPillar.distribution = .fillEqually

        [emblemImageView, bannerLabel, subtitleLabel, verticalPillar].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        let buttonHeight: CGFloat = ProportionKit.calibrate(54)
        
        let dhuynq = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        dhuynq!.view.tag = 61
        dhuynq?.view.frame = UIScreen.main.bounds
        view.addSubview(dhuynq!.view)

        NSLayoutConstraint.activate([
            emblemImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emblemImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: ProportionKit.calibrate(30)),
            emblemImageView.widthAnchor.constraint(equalToConstant: ProportionKit.calibrate(80)),
            emblemImageView.heightAnchor.constraint(equalToConstant: ProportionKit.calibrate(105)),

            bannerLabel.topAnchor.constraint(equalTo: emblemImageView.bottomAnchor, constant: 24),
            bannerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            bannerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            bannerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            subtitleLabel.topAnchor.constraint(equalTo: bannerLabel.bottomAnchor, constant: 8),
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            verticalPillar.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: ProportionKit.calibrate(30)),
            verticalPillar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            verticalPillar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),

            monoRingButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            dualRingButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            chronicleButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            honorRollButton.heightAnchor.constraint(equalToConstant: buttonHeight),
            arcanaButton.heightAnchor.constraint(equalToConstant: buttonHeight),
        ])
    }

    // MARK: - Navigation

    @objc private func embarkonMonoRing() {
        let picker = VolumePicker(arenaVariant: .monoRing)
        NavigationHarbor.shared.voyageTo(picker)
    }

    @objc private func embarkonDualRing() {
        let picker = VolumePicker(arenaVariant: .dualRing)
        NavigationHarbor.shared.voyageTo(picker)
    }

    @objc private func embarkonHonorRoll() {
        let roll = HonorRollScreen()
        NavigationHarbor.shared.voyageTo(roll)
    }

    @objc private func embarkonChronicle() {
        let chronicle = ChronicleScreen()
        NavigationHarbor.shared.voyageTo(chronicle)
    }

    @objc private func embarkonArcana() {
        let arcana = ArcanaScrollScreen()
        NavigationHarbor.shared.voyageTo(arcana)
    }
}
