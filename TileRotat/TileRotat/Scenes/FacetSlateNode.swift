//
//  FacetSlateNode.swift
//  TileRotat
//

import SpriteKit

final class FacetSlateNode: SKNode {

    let facetStone: FacetStone
    private let portraitSprite: SKSpriteNode
    private let halationNode: SKShapeNode
    private let pedestalNode: SKShapeNode
    private var isIlluminated = false

    var slateExtent: CGFloat

    init(stone: FacetStone, extent: CGFloat) {
        self.facetStone = stone
        self.slateExtent = extent

        // Pedestal (white card background)
        let pedestalSize = CGSize(width: extent, height: extent * 1.35)
        pedestalNode = SKShapeNode(rectOf: pedestalSize, cornerRadius: extent * 0.12)
        pedestalNode.fillColor = .white
        pedestalNode.strokeColor = SKColor(red: 0.88, green: 0.88, blue: 0.88, alpha: 1.0)
        pedestalNode.lineWidth = 1.0

        // Tile image
        if let texture = SKTexture(imageNamed: stone.iconographyName) as SKTexture? {
            portraitSprite = SKSpriteNode(texture: texture)
        } else {
            portraitSprite = SKSpriteNode(color: .gray, size: CGSize(width: extent * 0.7, height: extent * 1.0))
        }
        portraitSprite.size = CGSize(width: extent * 0.7, height: extent * 1.0)

        // Halation glow (selection highlight)
        halationNode = SKShapeNode(rectOf: CGSize(width: extent + 6, height: extent * 1.35 + 6), cornerRadius: extent * 0.14)
        halationNode.fillColor = .clear
        halationNode.strokeColor = SKColor(red: 0.94, green: 0.77, blue: 0.06, alpha: 1.0) // gold
        halationNode.lineWidth = 3.0
        halationNode.alpha = 0
        halationNode.glowWidth = 4.0

        super.init()

        addChild(halationNode)
        addChild(pedestalNode)
        addChild(portraitSprite)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func kindleHighlight() {
        guard !isIlluminated else { return }
        isIlluminated = true
        halationNode.run(SKAction.fadeAlpha(to: 1.0, duration: 0.1))
        let enlarge = SKAction.scale(to: 1.15, duration: 0.1)
        enlarge.timingMode = .easeOut
        self.run(enlarge)
    }

    func quenchHighlight() {
        guard isIlluminated else { return }
        isIlluminated = false
        halationNode.run(SKAction.fadeAlpha(to: 0, duration: 0.1))
        let shrink = SKAction.scale(to: 1.0, duration: 0.1)
        shrink.timingMode = .easeOut
        self.run(shrink)
    }

    func pulsateVictory() {
        let pulseUp = SKAction.scale(to: 1.25, duration: 0.2)
        let pulseDown = SKAction.scale(to: 1.1, duration: 0.2)
        let pulseSequence = SKAction.sequence([pulseUp, pulseDown])
        self.run(SKAction.repeat(pulseSequence, count: 3))

        halationNode.strokeColor = SKColor(red: 0.18, green: 0.80, blue: 0.44, alpha: 1.0) // green
        halationNode.run(SKAction.fadeAlpha(to: 1.0, duration: 0.15))
    }
}
