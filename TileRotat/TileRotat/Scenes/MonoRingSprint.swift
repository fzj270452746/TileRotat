//
//  MonoRingSprint.swift
//  TileRotat
//

import SpriteKit

protocol MonoRingSprintDelegate: AnyObject {
    func monoRingDidConcludeRound(score: Int, resultStone: FacetStone, isVictory: Bool)
}

final class MonoRingSprint: SKScene {

    weak var sprintDelegate: MonoRingSprintDelegate?

    private var facetSlates: [FacetSlateNode] = []
    private var stoneRoster: [FacetStone] = []
    private let stoneVolume: Int
    private var illuminatedIndex: Int = 0
    private var isRotating = false

    // Center display
    private let showcaseSprite = SKSpriteNode()
    private let showcasePedestal = SKShapeNode()

    // Background
    private let canvasBackdrop = SKShapeNode()

    var wagerBundle = MonoRingWagerBundle()

    init(volume: Int, size: CGSize) {
        self.stoneVolume = volume
        super.init(size: size)
        self.scaleMode = .resizeFill
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        forgeStoneRoster()
        arrangeCircularFormation()
        illuminateSlate(at: 0)
    }

    // MARK: - Setup

    private func forgeStoneRoster() {
        stoneRoster = FacetStone.conscriptRandomBattalion(volume: stoneVolume)
    }

    private func arrangeCircularFormation() {
        facetSlates.forEach { $0.removeFromParent() }
        facetSlates.removeAll()

        let halfHeight = size.height / 2.0
        let ringRadius = ProportionKit.meridianRadius(forVolume: stoneVolume, in: size)
        let slateExtent = ProportionKit.facetExtent(forVolume: stoneVolume, in: size)

        // Ensure the topmost tile (center + radius + half tile) fits within the scene
        let maxCenterY = halfHeight - ringRadius - slateExtent * 0.7
        let desiredCenterY = size.height * 0.12
        let ringCenterY = min(desiredCenterY, maxCenterY)

        // Setup center showcase
        setupShowcase(at: CGPoint(x: 0, y: ringCenterY), extent: slateExtent * 1.5)

        for (index, stone) in stoneRoster.enumerated() {
            let angle = -.pi / 2 + (2.0 * .pi / CGFloat(stoneVolume)) * CGFloat(index)
            let xPos = ringRadius * cos(angle)
            let yPos = ringCenterY + ringRadius * sin(angle)

            let slateNode = FacetSlateNode(stone: stone, extent: slateExtent)
            slateNode.position = CGPoint(x: xPos, y: yPos)
            slateNode.zPosition = 1
            addChild(slateNode)
            facetSlates.append(slateNode)
        }
    }

    private func setupShowcase(at center: CGPoint, extent: CGFloat) {
        // Pedestal
        let pedestalSize = CGSize(width: extent, height: extent * 1.35)
        let shape = SKShapeNode(rectOf: pedestalSize, cornerRadius: extent * 0.12)
        shape.fillColor = SKColor.white
        shape.strokeColor = SKColor(red: 0.88, green: 0.88, blue: 0.88, alpha: 1)
        shape.lineWidth = 2
        shape.position = center
        shape.zPosition = 2
        showcasePedestal.removeFromParent()
        addChild(shape)

        showcaseSprite.size = CGSize(width: extent * 0.7, height: extent * 1.0)
        showcaseSprite.position = center
        showcaseSprite.zPosition = 3
        showcaseSprite.removeFromParent()
        addChild(showcaseSprite)
    }

    // MARK: - Illumination

    private func illuminateSlate(at index: Int) {
        for (i, slate) in facetSlates.enumerated() {
            if i == index {
                slate.kindleHighlight()
            } else {
                slate.quenchHighlight()
            }
        }
        illuminatedIndex = index

        // Update showcase
        let stone = stoneRoster[index]
        showcaseSprite.texture = SKTexture(imageNamed: stone.iconographyName)
    }

    // MARK: - Rotation

    func igniteRotation(withBundle bundle: MonoRingWagerBundle) {
        guard !isRotating else { return }
        isRotating = true
        wagerBundle = bundle

        let terminusIndex = OrchidPivot.calculateTerminus(totalStones: stoneVolume)
        let cadenceSequence = OrchidPivot.forgeRotationCadence(
            totalStones: stoneVolume,
            terminusIndex: terminusIndex
        )

        executeRotationCascade(cadenceSequence: cadenceSequence, stepIndex: 0)
    }

    private func executeRotationCascade(cadenceSequence: [TimeInterval], stepIndex: Int) {
        guard stepIndex < cadenceSequence.count else {
            concludeRotation()
            return
        }

        let nextIndex = (illuminatedIndex + 1) % stoneVolume
        let delay = cadenceSequence[stepIndex]

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self else { return }
            self.illuminateSlate(at: nextIndex)
            self.executeRotationCascade(cadenceSequence: cadenceSequence, stepIndex: stepIndex + 1)
        }
    }

    private func concludeRotation() {
        isRotating = false
        let resultStone = stoneRoster[illuminatedIndex]
        let (score, isVictory) = OrchidPivot.adjudicateMonoRing(
            resultStone: resultStone,
            wagerBundle: wagerBundle
        )

        if isVictory {
            facetSlates[illuminatedIndex].pulsateVictory()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.sprintDelegate?.monoRingDidConcludeRound(
                score: score,
                resultStone: resultStone,
                isVictory: isVictory
            )
        }
    }

    // MARK: - Reset

    func resetForNewRound() {
        facetSlates.forEach { $0.removeFromParent() }
        facetSlates.removeAll()
        forgeStoneRoster()
        arrangeCircularFormation()
        illuminateSlate(at: 0)
    }
}
