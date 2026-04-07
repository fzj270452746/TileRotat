//
//  DualRingSprint.swift
//  TileRotat
//

import SpriteKit

protocol DualRingSprintDelegate: AnyObject {
    func dualRingDidConcludeRound(score: Int, topStone: FacetStone, bottomStone: FacetStone, isVictory: Bool)
}

final class DualRingSprint: SKScene {

    weak var sprintDelegate: DualRingSprintDelegate?

    private var upperSlates: [FacetSlateNode] = []
    private var lowerSlates: [FacetSlateNode] = []
    private var stoneRoster: [FacetStone] = []
    private let stoneVolume: Int

    private var upperIlluminatedIndex: Int = 0
    private var lowerIlluminatedIndex: Int = 0
    private var isRotating = false

    // Center showcases
    private let upperShowcaseSprite = SKSpriteNode()
    private let lowerShowcaseSprite = SKSpriteNode()

    var chosenWager: DualRingWager?

    // Track completion of both rings
    private var upperFinished = false
    private var lowerFinished = false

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
        arrangeDoubleFormation()
        illuminateUpperSlate(at: 0)
        illuminateLowerSlate(at: 0)
    }

    // MARK: - Setup

    private func forgeStoneRoster() {
        stoneRoster = FacetStone.conscriptRandomBattalion(volume: stoneVolume)
    }

    private func arrangeDoubleFormation() {
        upperSlates.forEach { $0.removeFromParent() }
        lowerSlates.forEach { $0.removeFromParent() }
        upperSlates.removeAll()
        lowerSlates.removeAll()

        let slateExtent = ProportionKit.facetExtent(forVolume: stoneVolume, in: size) * 0.9
        let tileMargin = slateExtent * 0.7
        let halfHeight = size.height / 2.0
        let minGapFromCenter: CGFloat = size.height * 0.02

        // Cap ring radius so both rings fit within the scene
        let desiredRadius = ProportionKit.meridianRadius(forVolume: stoneVolume, in: size) * 0.75
        let maxRadius = (halfHeight - 2 * tileMargin - minGapFromCenter) / 2.0
        let ringRadius = min(desiredRadius, max(maxRadius, slateExtent))

        let upperCenterY = ringRadius + tileMargin + minGapFromCenter
        let lowerCenterY = -upperCenterY

        // Divider line
        let divider = SKShapeNode(rectOf: CGSize(width: size.width * 0.7, height: 1.5))
        divider.fillColor = SKColor(red: 0.85, green: 0.85, blue: 0.85, alpha: 1)
        divider.strokeColor = .clear
        divider.position = CGPoint(x: 0, y: 0)
        divider.zPosition = 0
        addChild(divider)

        // Upper ring showcase
        setupShowcase(sprite: upperShowcaseSprite, at: CGPoint(x: 0, y: upperCenterY), extent: slateExtent * 1.8)

        // Lower ring showcase
        setupShowcase(sprite: lowerShowcaseSprite, at: CGPoint(x: 0, y: lowerCenterY), extent: slateExtent * 1.8)

        // Place upper ring tiles
        for (index, stone) in stoneRoster.enumerated() {
            let angle = -.pi / 2 + (2.0 * .pi / CGFloat(stoneVolume)) * CGFloat(index)
            let xPos = ringRadius * cos(angle)
            let yPos = upperCenterY + ringRadius * sin(angle)

            let slateNode = FacetSlateNode(stone: stone, extent: slateExtent)
            slateNode.position = CGPoint(x: xPos, y: yPos)
            slateNode.zPosition = 1
            addChild(slateNode)
            upperSlates.append(slateNode)
        }

        // Place lower ring tiles (same tiles)
        for (index, stone) in stoneRoster.enumerated() {
            let angle = -.pi / 2 + (2.0 * .pi / CGFloat(stoneVolume)) * CGFloat(index)
            let xPos = ringRadius * cos(angle)
            let yPos = lowerCenterY + ringRadius * sin(angle)

            let slateNode = FacetSlateNode(stone: stone, extent: slateExtent)
            slateNode.position = CGPoint(x: xPos, y: yPos)
            slateNode.zPosition = 1
            addChild(slateNode)
            lowerSlates.append(slateNode)
        }
    }

    private func setupShowcase(sprite: SKSpriteNode, at center: CGPoint, extent: CGFloat) {
        let pedestalSize = CGSize(width: extent, height: extent * 1.35)
        let shape = SKShapeNode(rectOf: pedestalSize, cornerRadius: extent * 0.12)
        shape.fillColor = SKColor.white
        shape.strokeColor = SKColor(red: 0.88, green: 0.88, blue: 0.88, alpha: 1)
        shape.lineWidth = 2
        shape.position = center
        shape.zPosition = 2
        addChild(shape)

        sprite.size = CGSize(width: extent * 0.7, height: extent * 1.0)
        sprite.position = center
        sprite.zPosition = 3
        sprite.removeFromParent()
        addChild(sprite)
    }

    // MARK: - Illumination

    private func illuminateUpperSlate(at index: Int) {
        for (i, slate) in upperSlates.enumerated() {
            if i == index { slate.kindleHighlight() } else { slate.quenchHighlight() }
        }
        upperIlluminatedIndex = index
        let stone = stoneRoster[index]
        upperShowcaseSprite.texture = SKTexture(imageNamed: stone.iconographyName)
    }

    private func illuminateLowerSlate(at index: Int) {
        for (i, slate) in lowerSlates.enumerated() {
            if i == index { slate.kindleHighlight() } else { slate.quenchHighlight() }
        }
        lowerIlluminatedIndex = index
        let stone = stoneRoster[index]
        lowerShowcaseSprite.texture = SKTexture(imageNamed: stone.iconographyName)
    }

    // MARK: - Rotation

    func igniteRotation(withWager wager: DualRingWager) {
        guard !isRotating else { return }
        isRotating = true
        chosenWager = wager
        upperFinished = false
        lowerFinished = false

        // Upper ring
        let upperTerminus = OrchidPivot.calculateTerminus(totalStones: stoneVolume)
        let upperCadence = OrchidPivot.forgeRotationCadence(
            totalStones: stoneVolume,
            terminusIndex: upperTerminus
        )

        // Lower ring - different speed (more revolutions)
        let lowerTerminus = OrchidPivot.calculateTerminus(totalStones: stoneVolume)
        var lowerCadence = OrchidPivot.forgeRotationCadence(
            totalStones: stoneVolume,
            terminusIndex: lowerTerminus
        )
        // Make lower ring faster by scaling down intervals
        lowerCadence = lowerCadence.map { $0 * 0.75 }
        // Add extra revolution
        let extraSteps = stoneVolume
        for i in 0..<extraSteps {
            let progress = Double(lowerCadence.count + i) / Double(lowerCadence.count + extraSteps)
            lowerCadence.append(0.05 + 0.4 * pow(progress, 2.8))
        }

        executeUpperCascade(cadence: upperCadence, stepIndex: 0)
        executeLowerCascade(cadence: lowerCadence, stepIndex: 0)
    }

    private func executeUpperCascade(cadence: [TimeInterval], stepIndex: Int) {
        guard stepIndex < cadence.count else {
            upperFinished = true
            checkBothConcluded()
            return
        }

        let nextIndex = (upperIlluminatedIndex + 1) % stoneVolume
        let delay = cadence[stepIndex]

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self else { return }
            self.illuminateUpperSlate(at: nextIndex)
            self.executeUpperCascade(cadence: cadence, stepIndex: stepIndex + 1)
        }
    }

    private func executeLowerCascade(cadence: [TimeInterval], stepIndex: Int) {
        guard stepIndex < cadence.count else {
            lowerFinished = true
            checkBothConcluded()
            return
        }

        let nextIndex = (lowerIlluminatedIndex + 1) % stoneVolume
        let delay = cadence[stepIndex]

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self else { return }
            self.illuminateLowerSlate(at: nextIndex)
            self.executeLowerCascade(cadence: cadence, stepIndex: stepIndex + 1)
        }
    }

    private func checkBothConcluded() {
        guard upperFinished && lowerFinished else { return }
        concludeRotation()
    }

    private func concludeRotation() {
        isRotating = false

        let topStone = stoneRoster[upperIlluminatedIndex]
        let bottomStone = stoneRoster[lowerIlluminatedIndex]

        guard let wager = chosenWager else { return }

        let (score, isVictory) = OrchidPivot.adjudicateDualRing(
            topStone: topStone,
            bottomStone: bottomStone,
            wager: wager
        )

        if isVictory {
            upperSlates[upperIlluminatedIndex].pulsateVictory()
            lowerSlates[lowerIlluminatedIndex].pulsateVictory()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            self?.sprintDelegate?.dualRingDidConcludeRound(
                score: score,
                topStone: topStone,
                bottomStone: bottomStone,
                isVictory: isVictory
            )
        }
    }

    // MARK: - Reset

    func resetForNewRound() {
        removeAllChildren()
        upperSlates.removeAll()
        lowerSlates.removeAll()
        forgeStoneRoster()
        arrangeDoubleFormation()
        illuminateUpperSlate(at: 0)
        illuminateLowerSlate(at: 0)
    }
}
