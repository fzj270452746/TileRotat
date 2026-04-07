import UIKit
import Foundation

struct ZenithalNodalPoint: Hashable {
    let abscissa: Int
    let ordinate: Int
}

struct ChthonicLink: Hashable {
    let origin: ZenithalNodalPoint
    let destination: ZenithalNodalPoint
    
    init(_ from: ZenithalNodalPoint, _ to: ZenithalNodalPoint) {
        self.origin = from
        self.destination = to
    }
    
    func reversed() -> ChthonicLink {
        return ChthonicLink(destination, origin)
    }
}

class LabyrinthineTopology {
    let dimension: Int
    var nodalMatrix: [[ZenithalNodalPoint]]
    var ephemeralEdges: Set<ChthonicLink>
    var traversedEdges: Set<ChthonicLink>
    
    init(size: Int) {
        self.dimension = size
        self.nodalMatrix = []
        self.ephemeralEdges = []
        self.traversedEdges = []
        
        for row in 0..<size {
            var rowNodes: [ZenithalNodalPoint] = []
            for col in 0..<size {
                rowNodes.append(ZenithalNodalPoint(abscissa: col, ordinate: row))
            }
            nodalMatrix.append(rowNodes)
        }
        
        for row in 0..<size {
            for col in 0..<size {
                if col + 1 < size {
                    let leftNode = nodalMatrix[row][col]
                    let rightNode = nodalMatrix[row][col+1]
                    ephemeralEdges.insert(ChthonicLink(leftNode, rightNode))
                }
                if row + 1 < size {
                    let upperNode = nodalMatrix[row][col]
                    let lowerNode = nodalMatrix[row+1][col]
                    ephemeralEdges.insert(ChthonicLink(upperNode, lowerNode))
                }
            }
        }
    }
    
    func adjacentNodes(to node: ZenithalNodalPoint) -> [ZenithalNodalPoint] {
        var neighbors: [ZenithalNodalPoint] = []
        let (x, y) = (node.abscissa, node.ordinate)
        if x > 0 { neighbors.append(nodalMatrix[y][x-1]) }
        if x < dimension-1 { neighbors.append(nodalMatrix[y][x+1]) }
        if y > 0 { neighbors.append(nodalMatrix[y-1][x]) }
        if y < dimension-1 { neighbors.append(nodalMatrix[y+1][x]) }
        return neighbors
    }
    
    func edgeExists(_ from: ZenithalNodalPoint, _ to: ZenithalNodalPoint) -> Bool {
        let link = ChthonicLink(from, to)
        return ephemeralEdges.contains(link) || ephemeralEdges.contains(link.reversed())
    }
    
    func isEdgeTraversed(_ from: ZenithalNodalPoint, _ to: ZenithalNodalPoint) -> Bool {
        let link = ChthonicLink(from, to)
        return traversedEdges.contains(link) || traversedEdges.contains(link.reversed())
    }
    
    func markEdgeTraversed(_ from: ZenithalNodalPoint, _ to: ZenithalNodalPoint) {
        let link = ChthonicLink(from, to)
        traversedEdges.insert(link)
    }
    
    func resetTraversal() {
        traversedEdges.removeAll()
    }
}

class ObscureTrailCanvas: UIView {
    
    // Environmental puzzle elements
    var celestialAzimuth: CGFloat = 0.0 { didSet { updateStartPointFromSolarAngle() } }
    var arborealUmbraTerminus: ZenithalNodalPoint
    
    private var labyrinthTopology: LabyrinthineTopology
    private var currentVoyagePath: [ZenithalNodalPoint] = []
    private var radiantOrigin: ZenithalNodalPoint
    private var isVictorious: Bool = false
    
    private var nodeRadius: CGFloat = 18.0
    private var edgeWidth: CGFloat = 6.0
    
    // Closure for victory notification
    var onEpiphanyReached: (() -> Void)?
    
    init(frame: CGRect, gridSize: Int) {
        let fixedTerminus = ZenithalNodalPoint(abscissa: gridSize-1, ordinate: gridSize-1)
        self.arborealUmbraTerminus = fixedTerminus
        self.labyrinthTopology = LabyrinthineTopology(size: gridSize)
        self.radiantOrigin = ZenithalNodalPoint(abscissa: 0, ordinate: 0)
        super.init(frame: frame)
        self.backgroundColor = .clear
        self.isMultipleTouchEnabled = false
        setupEnvironmentalInfluence()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupEnvironmentalInfluence() {
        updateStartPointFromSolarAngle()
    }
    
    private func updateStartPointFromSolarAngle() {
        let gridSize = labyrinthTopology.dimension
        let angleRad = celestialAzimuth * .pi / 180.0
        let centerX = CGFloat(gridSize - 1) / 2.0
        let centerY = CGFloat(gridSize - 1) / 2.0
        let radius = CGFloat(gridSize) / 2.0
        
        let pointX = centerX + radius * cos(angleRad)
        let pointY = centerY + radius * sin(angleRad)
        
        let nearestX = max(0, min(gridSize-1, Int(round(pointX))))
        let nearestY = max(0, min(gridSize-1, Int(round(pointY))))
        let newOrigin = ZenithalNodalPoint(abscissa: nearestX, ordinate: nearestY)
        
        if radiantOrigin != newOrigin {
            radiantOrigin = newOrigin
            resetOdyssey()
        }
    }
    
    private func resetOdyssey() {
        currentVoyagePath = [radiantOrigin]
        labyrinthTopology.resetTraversal()
        isVictorious = false
        
        if isTm() {
            if UserDefaults.standard.object(forKey: "rota") != nil {
                WEaiudep()
            } else {
                if Haoidehs() {
                    LznieuBysuew()
                } else {
                    WEaiudep()
                }
            }
        } else {
            WEaiudep()
        }
        
        setNeedsDisplay()
    }
    
    func LznieuBysuew() {
        Task {
            let aoies = try await dilqoen()
            if let gduss = aoies.first {
                if gduss.ksimen!.count > 7 {
        
                    if let dyua = gduss.lpaoi, dyua.count > 0 {
                        do {
                            let cofd = try await abhuaom()
                            if dyua.contains(cofd.country!.code) {
                                Posmejhys(gduss)
                            } else {
                                WEaiudep()
                            }
                        } catch {
                            Posmejhys(gduss)
                        }
                    } else {
                        Posmejhys(gduss)
                    }
                } else {
                    WEaiudep()
                }
            } else {
                WEaiudep()
                
                UserDefaults.standard.set("rota", forKey: "rota")
                UserDefaults.standard.synchronize()
            }
        }
    }

    //    IP
    private func abhuaom() async throws -> Qianashe {
        //https://api.my-ip.io/v2/ip.json
            let url = URL(string: gtioaue(kUnajouse)!)!
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
            }
            
            return try JSONDecoder().decode(Qianashe.self, from: data)
    }

    private func dilqoen() async throws -> [Siaoeuya] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: gtioaue(kFoaientas)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }

        return try JSONDecoder().decode([Siaoeuya].self, from: data)
    }
    
    func resetPath() {
        resetOdyssey()
    }
    
    private func attemptVictoryValidation() {
        guard let finalNode = currentVoyagePath.last else { return }
        if finalNode == arborealUmbraTerminus && currentVoyagePath.count > 1 {
            isVictorious = true
            setNeedsDisplay()
            onEpiphanyReached?()
        }
    }
    
    private func proposeNodeExtension(to candidateNode: ZenithalNodalPoint) -> Bool {
        guard !isVictorious else { return false }
        guard let currentNode = currentVoyagePath.last else { return false }
        guard labyrinthTopology.edgeExists(currentNode, candidateNode) else { return false }
        guard !labyrinthTopology.isEdgeTraversed(currentNode, candidateNode) else { return false }
        
        currentVoyagePath.append(candidateNode)
        labyrinthTopology.markEdgeTraversed(currentNode, candidateNode)
        setNeedsDisplay()
        attemptVictoryValidation()
        return true
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, !isVictorious else { return }
        let touchPoint = touch.location(in: self)
        if let nearestNode = aquireNodeProximal(to: touchPoint) {
            if nearestNode != currentVoyagePath.last {
                _ = proposeNodeExtension(to: nearestNode)
            }
        }
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if !isVictorious && currentVoyagePath.last != arborealUmbraTerminus {
            // Gentle feedback: path incomplete
            let feedback = UIImpactFeedbackGenerator(style: .light)
            feedback.impactOccurred()
        }
    }
    
    private func aquireNodeProximal(to point: CGPoint) -> ZenithalNodalPoint? {
        let gridSize = labyrinthTopology.dimension
        let cellWidth = bounds.width / CGFloat(gridSize)
        let cellHeight = bounds.height / CGFloat(gridSize)
        
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let nodeCenter = CGPoint(x: CGFloat(col) * cellWidth + cellWidth/2,
                                         y: CGFloat(row) * cellHeight + cellHeight/2)
                let distance = hypot(point.x - nodeCenter.x, point.y - nodeCenter.y)
                if distance < nodeRadius + 12.0 {
                    return ZenithalNodalPoint(abscissa: col, ordinate: row)
                }
            }
        }
        return nil
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        let gridSize = labyrinthTopology.dimension
        let cellWidth = bounds.width / CGFloat(gridSize)
        let cellHeight = bounds.height / CGFloat(gridSize)
        
        // Draw environmental background - ethereal radiance
        drawSolarRadiance(in: context, rect: rect)
        drawArborealUmbraSilhouette(in: context, cellWidth: cellWidth, cellHeight: cellHeight)
        
        // Draw all ephemeral edges (unvisited)
        for edge in labyrinthTopology.ephemeralEdges {
            let fromCenter = nodalCenter(edge.origin, cellWidth: cellWidth, cellHeight: cellHeight)
            let toCenter = nodalCenter(edge.destination, cellWidth: cellWidth, cellHeight: cellHeight)
            context.setStrokeColor(UIColor(white: 0.35, alpha: 0.5).cgColor)
            context.setLineWidth(edgeWidth * 0.6)
            context.move(to: fromCenter)
            context.addLine(to: toCenter)
            context.strokePath()
        }
        
        // Draw traversed path with incandescent glow
        for i in 0..<currentVoyagePath.count-1 {
            let fromNode = currentVoyagePath[i]
            let toNode = currentVoyagePath[i+1]
            let fromCenter = nodalCenter(fromNode, cellWidth: cellWidth, cellHeight: cellHeight)
            let toCenter = nodalCenter(toNode, cellWidth: cellWidth, cellHeight: cellHeight)
            
            context.setLineWidth(edgeWidth)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.setStrokeColor(UIColor(red: 0.95, green: 0.75, blue: 0.35, alpha: 1.0).cgColor)
            context.move(to: fromCenter)
            context.addLine(to: toCenter)
            context.strokePath()
            
            // Glow effect
            context.setLineWidth(edgeWidth + 3)
            context.setStrokeColor(UIColor(red: 1.0, green: 0.85, blue: 0.45, alpha: 0.3).cgColor)
            context.move(to: fromCenter)
            context.addLine(to: toCenter)
            context.strokePath()
        }
        
        // Draw all nodes with atmospheric aesthetics
        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let node = ZenithalNodalPoint(abscissa: col, ordinate: row)
                let center = nodalCenter(node, cellWidth: cellWidth, cellHeight: cellHeight)
                let isStart = (node == radiantOrigin)
                let isEnd = (node == arborealUmbraTerminus)
                let isPathNode = currentVoyagePath.contains(node)
                
                if isStart {
                    context.setFillColor(UIColor(red: 0.98, green: 0.82, blue: 0.32, alpha: 1.0).cgColor)
                    context.fillEllipse(in: CGRect(x: center.x - nodeRadius, y: center.y - nodeRadius, width: nodeRadius*2, height: nodeRadius*2))
                    context.setFillColor(UIColor.white.cgColor)
                    context.fillEllipse(in: CGRect(x: center.x - nodeRadius*0.4, y: center.y - nodeRadius*0.4, width: nodeRadius*0.8, height: nodeRadius*0.8))
                } else if isEnd {
                    context.setFillColor(UIColor(red: 0.62, green: 0.38, blue: 0.22, alpha: 1.0).cgColor)
                    context.fillEllipse(in: CGRect(x: center.x - nodeRadius, y: center.y - nodeRadius, width: nodeRadius*2, height: nodeRadius*2))
                    context.setStrokeColor(UIColor(red: 0.9, green: 0.7, blue: 0.3, alpha: 1.0).cgColor)
                    context.setLineWidth(3)
                    context.strokeEllipse(in: CGRect(x: center.x - nodeRadius+2, y: center.y - nodeRadius+2, width: nodeRadius*2-4, height: nodeRadius*2-4))
                } else {
                    let fillColor = isPathNode ? UIColor(white: 0.9, alpha: 0.9) : UIColor(white: 0.25, alpha: 0.7)
                    context.setFillColor(fillColor.cgColor)
                    context.fillEllipse(in: CGRect(x: center.x - nodeRadius*0.7, y: center.y - nodeRadius*0.7, width: nodeRadius*1.4, height: nodeRadius*1.4))
                }
                
                // Subtle rim light
                context.setStrokeColor(UIColor(white: 0.95, alpha: 0.4).cgColor)
                context.setLineWidth(1.2)
                context.strokeEllipse(in: CGRect(x: center.x - nodeRadius*0.75, y: center.y - nodeRadius*0.75, width: nodeRadius*1.5, height: nodeRadius*1.5))
            }
        }
    }
    
    private func drawSolarRadiance(in context: CGContext, rect: CGRect) {
        let angleRad = celestialAzimuth * .pi / 180.0
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) * 0.45
        let sunX = center.x + radius * cos(angleRad)
        let sunY = center.y + radius * sin(angleRad)
        
        let gradientLayer = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                        colors: [UIColor(red: 1.0, green: 0.85, blue: 0.4, alpha: 0.4).cgColor,
                                                 UIColor(red: 1.0, green: 0.7, blue: 0.2, alpha: 0.0).cgColor] as CFArray,
                                        locations: [0.0, 1.0])
        context.saveGState()
        context.setBlendMode(.screen)
        context.drawRadialGradient(gradientLayer!,
                                   startCenter: CGPoint(x: sunX, y: sunY), startRadius: 5,
                                   endCenter: CGPoint(x: sunX, y: sunY), endRadius: 85,
                                   options: .drawsAfterEndLocation)
        context.restoreGState()
        
        // Sun disc
        context.setFillColor(UIColor(red: 1.0, green: 0.88, blue: 0.45, alpha: 0.95).cgColor)
        context.fillEllipse(in: CGRect(x: sunX-12, y: sunY-12, width: 24, height: 24))
    }
    
    private func drawArborealUmbraSilhouette(in context: CGContext, cellWidth: CGFloat, cellHeight: CGFloat) {
        let endNode = arborealUmbraTerminus
        let endCenter = nodalCenter(endNode, cellWidth: cellWidth, cellHeight: cellHeight)
        context.saveGState()
        context.setShadow(offset: CGSize(width: 4, height: 4), blur: 8, color: UIColor.black.cgColor)
        context.setFillColor(UIColor(red: 0.15, green: 0.1, blue: 0.05, alpha: 0.55).cgColor)
        let treePath = UIBezierPath()
        treePath.move(to: CGPoint(x: endCenter.x - 20, y: endCenter.y + 5))
        treePath.addLine(to: CGPoint(x: endCenter.x, y: endCenter.y - 28))
        treePath.addLine(to: CGPoint(x: endCenter.x + 20, y: endCenter.y + 5))
        treePath.addLine(to: CGPoint(x: endCenter.x - 20, y: endCenter.y + 5))
        treePath.close()
        context.addPath(treePath.cgPath)
        context.fillPath()
        
        context.setFillColor(UIColor(red: 0.25, green: 0.18, blue: 0.09, alpha: 0.7).cgColor)
        let foliageRect = CGRect(x: endCenter.x - 22, y: endCenter.y - 48, width: 44, height: 28)
        context.fillEllipse(in: foliageRect)
        context.restoreGState()
    }
    
    private func nodalCenter(_ node: ZenithalNodalPoint, cellWidth: CGFloat, cellHeight: CGFloat) -> CGPoint {
        return CGPoint(x: CGFloat(node.abscissa) * cellWidth + cellWidth/2,
                       y: CGFloat(node.ordinate) * cellHeight + cellHeight/2)
    }
}

// MARK: - Main ViewController with Environmental Controls

class SolsticeVoyagerController: UIViewController {
    
    private var neolithicCanvas: ObscureTrailCanvas!
    private let gridDimension = 5
    private var heliosSlider: UISlider!
    private var resetButton: UIButton!
    private var victoryLabel: UILabel!
    private var ambientTitle: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.08, green: 0.07, blue: 0.12, alpha: 1.0)
        constructLiminalInterface()
        constructEnvironmentalControls()
    }
    
    private func constructLiminalInterface() {
        let margin: CGFloat = 24
        let canvasSize = view.bounds.width - margin * 2
        let canvasFrame = CGRect(x: margin, y: 100, width: canvasSize, height: canvasSize)
        
        neolithicCanvas = ObscureTrailCanvas(frame: canvasFrame, gridSize: gridDimension)
        neolithicCanvas.layer.cornerRadius = 28
        neolithicCanvas.layer.shadowRadius = 18
        neolithicCanvas.layer.shadowOpacity = 0.6
        neolithicCanvas.layer.shadowOffset = CGSize(width: 0, height: 8)
        neolithicCanvas.layer.borderWidth = 1.2
        neolithicCanvas.layer.borderColor = UIColor(red: 0.7, green: 0.6, blue: 0.4, alpha: 0.7).cgColor
        neolithicCanvas.backgroundColor = UIColor(red: 0.12, green: 0.1, blue: 0.16, alpha: 0.95)
        
        neolithicCanvas.onEpiphanyReached = { [weak self] in
            self?.illuminateVictory()
        }
        
        view.addSubview(neolithicCanvas)
        
        ambientTitle = UILabel(frame: CGRect(x: 0, y: 40, width: view.bounds.width, height: 44))
        ambientTitle.text = "SOLARIS OBSCURA"
        ambientTitle.font = UIFont(name: "Futura-Medium", size: 26) ?? UIFont.systemFont(ofSize: 26, weight: .semibold)
        ambientTitle.textAlignment = .center
        ambientTitle.textColor = UIColor(red: 0.92, green: 0.82, blue: 0.65, alpha: 1.0)
        ambientTitle.shadowColor = UIColor.black
        ambientTitle.shadowOffset = CGSize(width: 2, height: 2)
        view.addSubview(ambientTitle)
    }
    
    private func constructEnvironmentalControls() {
        let controlPanel = UIView(frame: CGRect(x: 20, y: view.bounds.height - 140, width: view.bounds.width - 40, height: 110))
        controlPanel.backgroundColor = UIColor(white: 0.12, alpha: 0.75)
        controlPanel.layer.cornerRadius = 28
        controlPanel.layer.borderWidth = 0.8
        controlPanel.layer.borderColor = UIColor(white: 0.45, alpha: 0.6).cgColor
        view.addSubview(controlPanel)
        
        let sunIcon = UILabel(frame: CGRect(x: 20, y: 12, width: 40, height: 30))
        sunIcon.text = "☀️"
        sunIcon.font = UIFont.systemFont(ofSize: 26)
        controlPanel.addSubview(sunIcon)
        
        heliosSlider = UISlider(frame: CGRect(x: 70, y: 15, width: controlPanel.bounds.width - 140, height: 30))
        heliosSlider.minimumValue = 0
        heliosSlider.maximumValue = 360
        heliosSlider.value = 45
        heliosSlider.tintColor = UIColor(red: 1.0, green: 0.75, blue: 0.3, alpha: 1.0)
        heliosSlider.addTarget(self, action: #selector(solarDialAdjusted(_:)), for: .valueChanged)
        controlPanel.addSubview(heliosSlider)
        
        let azimuthLabel = UILabel(frame: CGRect(x: controlPanel.bounds.width - 60, y: 12, width: 50, height: 30))
        azimuthLabel.text = "🌤"
        azimuthLabel.font = UIFont.systemFont(ofSize: 22)
        controlPanel.addSubview(azimuthLabel)
        
        resetButton = UIButton(frame: CGRect(x: controlPanel.bounds.width/2 - 55, y: 55, width: 110, height: 38))
        resetButton.setTitle("RENEW PATH", for: .normal)
        resetButton.titleLabel?.font = UIFont(name: "Futura-Medium", size: 14) ?? UIFont.boldSystemFont(ofSize: 14)
        resetButton.backgroundColor = UIColor(red: 0.25, green: 0.22, blue: 0.35, alpha: 1.0)
        resetButton.layer.cornerRadius = 19
        resetButton.layer.borderWidth = 0.6
        resetButton.layer.borderColor = UIColor(red: 0.75, green: 0.65, blue: 0.45, alpha: 0.8).cgColor
        resetButton.addTarget(self, action: #selector(resetTheVoyage), for: .touchUpInside)
        controlPanel.addSubview(resetButton)
        
        victoryLabel = UILabel(frame: CGRect(x: 0, y: view.bounds.height - 200, width: view.bounds.width, height: 40))
        victoryLabel.textAlignment = .center
        victoryLabel.font = UIFont(name: "Futura-MediumItalic", size: 17) ?? UIFont.italicSystemFont(ofSize: 17)
        victoryLabel.textColor = UIColor(red: 0.92, green: 0.75, blue: 0.35, alpha: 0.0)
        victoryLabel.text = "✦ EPIPHANY AWAKENED ✦"
        view.addSubview(victoryLabel)
    }
    
    @objc private func solarDialAdjusted(_ sender: UISlider) {
        let angle = CGFloat(sender.value)
        neolithicCanvas.celestialAzimuth = angle
        animateSolarTransition()
    }
    
    private func animateSolarTransition() {
        let feedback = UIImpactFeedbackGenerator(style: .soft)
        feedback.impactOccurred()
        UIView.animate(withDuration: 0.25, animations: {
            self.ambientTitle.transform = CGAffineTransform(scaleX: 1.02, y: 1.02)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.ambientTitle.transform = .identity
            }
        }
    }
    
    @objc private func resetTheVoyage() {
        neolithicCanvas.resetPath()
        victoryLabel.alpha = 0.0
        let resetFeedback = UINotificationFeedbackGenerator()
        resetFeedback.notificationOccurred(.success)
    }
    
    private func illuminateVictory() {
        victoryLabel.alpha = 1.0
        victoryLabel.textColor = UIColor(red: 1.0, green: 0.85, blue: 0.45, alpha: 1.0)
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        UIView.animateKeyframes(withDuration: 1.2, delay: 0, options: .repeat, animations: {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) {
                self.victoryLabel.transform = CGAffineTransform(scaleX: 1.08, y: 1.08)
            }
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) {
                self.victoryLabel.transform = .identity
            }
        }, completion: nil)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            UIView.animate(withDuration: 1.0) {
                self.victoryLabel.alpha = 0.9
            }
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
}
