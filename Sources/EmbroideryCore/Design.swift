// Editable design data uses millimeters, with the origin at the hoop center and Y pointing up.
// Geometry is saved independently of the generated needle movements.
import Foundation

public struct Point: Codable, Hashable, Sendable {
    public var x: Double
    public var y: Double
    public init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
    public static func + (a: Self, b: Self) -> Self { .init(a.x + b.x, a.y + b.y) }
    public static func - (a: Self, b: Self) -> Self { .init(a.x - b.x, a.y - b.y) }
    public static func * (a: Self, b: Double) -> Self { .init(a.x * b, a.y * b) }
    public func distance(to p: Self) -> Double { hypot(x - p.x, y - p.y) }
    public var finite: Bool { x.isFinite && y.isFinite }
    /// This point turned around `origin` to the nearest step of `step` degrees (0°, 15°, 30°…, counted
    /// counterclockwise from pointing right), at the same distance from it: for drawing straight lines while holding
    /// Control. The origin itself stays as it is.
    public func snappedToAngle(around origin: Point, step: Double = 15) -> Point {
        let length = distance(to: origin)
        guard length > 0 else { return self }
        let radians = (atan2(y - origin.y, x - origin.x) * 180 / .pi / step).rounded() * step * .pi / 180
        return Point(origin.x + cos(radians) * length, origin.y + sin(radians) * length)
    }
}

public struct PathNode: Codable, Hashable, Sendable {
    public var point: Point
    public var smooth: Bool
    /// Optional Bézier handles, as absolute positions in millimeters. `inHandle` shapes the curve arriving at
    /// this node and `outHandle` the curve leaving it. When nil, a smooth node uses the automatic curve shape.
    /// Nil handles are left out of saved files, so projects without handles keep their old format.
    public var inHandle: Point?
    public var outHandle: Point?
    public init(_ point: Point, smooth: Bool = false, inHandle: Point? = nil, outHandle: Point? = nil) {
        self.point = point; self.smooth = smooth; self.inHandle = inHandle; self.outHandle = outHandle
    }
    public var hasHandles: Bool { inHandle != nil || outHandle != nil }
    /// The same node walked in the opposite direction (as when a satin rail is reversed): its handles swap roles.
    public var reversedDirection: PathNode { PathNode(point, smooth: smooth, inHandle: outHandle, outHandle: inHandle) }
    /// Moves the node and its handles together, so mirroring or rotating keeps the curve's shape.
    public mutating func transform(_ body: (Point) -> Point) {
        point = body(point); inHandle = inHandle.map(body); outHandle = outHandle.map(body)
    }
    /// Pen-style drawing: dragging away from a new node toward `p` makes it smooth, with its outgoing handle at
    /// `p` and its incoming handle mirrored on the other side, so the curve flows through the node.
    public mutating func pullHandles(toward p: Point) {
        smooth = true; outHandle = p; inHandle = point + (point - p)
    }
    /// Switches between corner and smooth. Corners have no handles, so switching to corner removes them.
    public mutating func toggleSmooth() {
        smooth.toggle()
        if !smooth { inHandle = nil; outHandle = nil }
    }
}

public struct ThreadColor: Codable, Hashable, Sendable {
    public var name: String
    public var hex: Int
    /// The thread maker and its color number, when the thread was matched to a thread chart (ThreadCharts.swift).
    /// Both are optional, so projects saved before thread charts existed open unchanged.
    public var brand: String?
    public var code: String?
    public init(_ name: String, _ hex: Int, brand: String? = nil, code: String? = nil) {
        self.name = name; self.hex = hex; self.brand = brand; self.code = code
    }
    /// False for a color no file should hold: outside 0x000000…0xFFFFFF, or a name, brand or number far too long.
    public var isValid: Bool { (0...0xffffff).contains(hex) && name.count <= 256 && (brand?.count ?? 0) <= 100 && (code?.count ?? 0) <= 100 }
    /// "Madeira Polyneon 1610" for a chart thread, or nil for a plain color.
    public var chartLabel: String? {
        let parts = [brand, code].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }
    public static let palette: [Self] = [
        .init("Ocean", 0x167C80), .init("Coral", 0xDC6552), .init("Ink", 0x293742),
        .init("Gold", 0xCCA550), .init("Fern", 0x72966B), .init("Violet", 0x8774B3),
        .init("Rose", 0xCA839C), .init("Ivory", 0xE8DDCB)
    ]
}

public struct RunObject: Codable, Hashable, Identifiable, Sendable {
    public var id = UUID()
    public var name: String
    public var nodes: [PathNode]
    public var color: ThreadColor
    public var stitchLength = 2.5
    public var closed = false
    public var visible = true
    public var locked = false
    public var tieIn = true
    public var tieOut = true
    public var trimAfter = true
    /// With trimAfter on: true cuts the thread however close the next object starts; nil (older files too) cuts it
    /// only when the next object starts at least the design's trim distance away. `trimRule` reads both as one choice.
    public var trimAlways: Bool?
    public var stopAfter = false
    /// With tieIn / tieOut on: true ties only when the move is far or the thread is cut (Connectors.swift); nil (older
    /// files too) ties every time. `tieInRule` / `tieOutRule` read each pair as one choice.
    public var tieInWhenFar: Bool?
    public var tieOutWhenFar: Bool?
    /// How the needle gets to the next object: nil (older files too) jumps; `.run` sews running stitches there for
    /// the next object to cover, with no trim and no ties (Connectors.swift).
    public var connector: Connector?
    /// True when Stop after was turned on by Stop at Jumps (JumpStops.swift), which may turn it off again; nil once
    /// Stop after is switched by hand, so stops like appliqué's are never touched.
    public var stopForJump: Bool?
    // Optional additions allow v0.1 running projects to decode without rewriting them.
    public var digitizing: DigitizingSettings?
    public var holes: [[PathNode]]?
    public var rawStitches: RawStitchBlock?
    /// Optional points (mm) where this object should start and end sewing. The stitch engine picks the
    /// sewing direction, starting node or fill corner that best matches them; nil keeps the default order.
    public var entry: Point?
    public var exit: Point?
    /// Objects sharing a group ID are selected and moved together. Grouping never changes the stitches. This is the
    /// object's own (innermost) group: lettering, monograms, copies along a line and the like find their parts by it.
    public var groupID: UUID?
    /// The groups wrapped around `groupID`, when groups were grouped together: innermost first, outermost last. nil
    /// when the object's own group is its outermost. (Group adds one; Ungroup takes the outermost off.)
    public var outerGroups: [UUID]?
    /// The group a click selects and that moves as one: the outermost group the object is in.
    public var topGroup: UUID? { outerGroups?.last ?? groupID }
    /// For letters made by the lettering tool: the recipe to rebuild them when the text is edited.
    public var lettering: LetteringSpec?
    /// For letters made by the lettering tool: which letter this part belongs to, as line × 1000 + the letter's place
    /// in its line (the key `LetteringSpec.letterOffsets` uses). Edit Nodes moves a letter's parts together by it.
    public var letterKey: Int?
    /// Objects sharing a branch ID were branched (Branching.swift): one after another in the same thread, they're
    /// joined by travel runs instead of trims.
    public var branchID: UUID?
    /// Stitches edited by hand with Edit Stitch (StitchEdits.swift), or nil.
    public var stitchEdits: StitchEdits?
    /// For the parts of a monogram (Monogram.swift): the recipe to rebuild it.
    public var monogram: MonogramSpec?
    /// Set on an unstitched line that guides a fill: the fill's id. A guided fill's rows follow it (GuidedFill.swift).
    public var guideFor: UUID?
    /// Set on the guide line of copies along a line (LineRepeat.swift): their settings. Its `guideFor` is their id.
    public var lineRepeat: LineRepeat?
    /// Set on each object of a copy along a line (LineRepeat.swift): which set and copy it belongs to.
    public var repeatCopy: RepeatCopy?
    /// Set on the second color of a color blend (ColorBlend.swift): the id of the first color's layer, the gradient
    /// fill it lies on. The two keep the same shape and opposite angles (`Design.syncBlends`).
    public var blendOf: UUID?
    public var kind: StitchKind { rawStitches != nil ? .raw : digitizing?.kind ?? .run }
    public var settings: DigitizingSettings { digitizing ?? DigitizingSettings(kind: .run) }
    /// What the stitches are called in lists: the stitch kind, naming the fill style for fills (such as "Contour Fill").
    public var stitchTitle: String {
        if kind == .run, let style = settings.runStyle, style != .running { return style.title }
        if kind == .run && (settings.runPasses ?? 1) > 1 { return "Bean" }
        return kind == .fill && (settings.fillStyle ?? .tatami) != .tatami ? "\(settings.fillStyle!.title) Fill" : kind.title
    }
    public var allNodes: [PathNode] { if let raw=rawStitches{return [PathNode(raw.start)]+raw.commands.map{PathNode($0.point)}};return nodes + (holes ?? []).flatMap { $0 } }
    public mutating func transform(_ body: (Point) -> Point) {
        if rawStitches != nil {rawStitches!.start=body(rawStitches!.start);for i in rawStitches!.commands.indices{rawStitches!.commands[i].point=body(rawStitches!.commands[i].point)}}
        for i in nodes.indices { nodes[i].transform(body) }
        if holes != nil { for r in holes!.indices { for i in holes![r].indices { holes![r][i].transform(body) } } }
        entry = entry.map(body); exit = exit.map(body)
        lettering?.transform(body); monogram?.transform(body); repeatCopy?.transform(body)
        if let path = lineRepeat?.path { lineRepeat?.path = path.map(body) }
        if let center = digitizing?.radialCenter { digitizing?.radialCenter = body(center) }
        if let lines = digitizing?.angleLines { digitizing?.angleLines = lines.map { $0.map(body) } }
        if let guide = digitizing?.guideLine { digitizing?.guideLine = guide.map(body) }
        // The line's length is how far apart its ends are, so it stretches as they move (resizing the shape).
        if let length = digitizing?.angleLineLength, let center = digitizing?.angleLineCenter, let angle = digitizing?.angle {
            let half = Point(cos(angle * .pi / 180), sin(angle * .pi / 180)) * (length / 2)
            digitizing?.angleLineLength = body(center + half).distance(to: body(center - half))
        }
        if let center = digitizing?.angleLineCenter { digitizing?.angleLineCenter = body(center) }
        // Edited stitches move with the object, and still count as made from it.
        if stitchEdits != nil { for s in stitchEdits!.sections.indices { stitchEdits!.sections[s].points = stitchEdits!.sections[s].points.map(body) } }
        refreshStitchEdits()
    }
    /// A copy whose nodes are ordered to begin at the chosen start point (running and satin only).
    /// Open running paths and satin columns sew from whichever end is nearer `entry`; closed running
    /// outlines start at the point on the outline nearest it. With only an end point, the object is ordered to
    /// finish there instead: an open one starts at its other end, a closed one starts (and so ends) nearest it.
    /// Without either point the object is returned unchanged.
    public func sewingOrder() -> RunObject {
        guard let target = entry ?? exit, rawStitches == nil, nodes.count >= 2 else { return self }
        let finishAtTarget = entry == nil   // only an end point is set
        var copy = self
        switch kind {
        case .run, .vector:
            if closed {
                // Find the point on the outline nearest the start marker, split the curve there (the shape is
                // unchanged), and begin sewing from that new node.
                var ring = RunningEngine.withExplicitHandles(nodes, closed: true)
                var best = (segment: 0, t: 0.0, distance: Double.infinity)
                for i in ring.indices {
                    let (a, b, c, d) = RunningEngine.controls(ring, closed: true, segment: i)
                    for step in 0...64 {
                        let t = Double(step) / 64, distance = RunningEngine.bezierPoint(a, b, c, d, t).distance(to: target)
                        if distance < best.distance { best = (i, t, distance) }
                    }
                }
                var start = best.t >= 0.999 ? (best.segment + 1) % ring.count : best.segment
                if best.t > 0.001 && best.t < 0.999 {
                    let (a, b, c, d) = RunningEngine.controls(ring, closed: true, segment: best.segment)
                    let (left, right) = RunningEngine.split(a, b, c, d, at: best.t)
                    ring[best.segment].outHandle = left.1
                    ring[(best.segment + 1) % ring.count].inHandle = right.2
                    ring.insert(PathNode(left.3, smooth: true, inHandle: left.2, outHandle: right.1), at: best.segment + 1)
                    start = best.segment + 1
                }
                copy.nodes = Array(ring[start...] + ring[..<start])
            } else if (nodes.last!.point.distance(to: target) < nodes.first!.point.distance(to: target)) != finishAtTarget {
                copy.nodes = nodes.reversed().map(\.reversedDirection)
            }
        case .satin:
            // Compare the column's two ends by the middle of their first and last edge pairs.
            guard nodes.count >= 4 else { return self }
            if closed {
                // A closed column (such as a border) starts at whichever edge pair is nearest the start marker.
                let nearest = stride(from: 0, to: nodes.count - 1, by: 2).min { ((nodes[$0].point + nodes[$0 + 1].point) * 0.5).distance(to: target) < ((nodes[$1].point + nodes[$1 + 1].point) * 0.5).distance(to: target) }!
                copy.nodes = Array(nodes[nearest...] + nodes[..<nearest])
                return copy
            }
            let first = (nodes[0].point + nodes[1].point) * 0.5, last = (nodes[nodes.count - 2].point + nodes[nodes.count - 1].point) * 0.5
            if (last.distance(to: target) < first.distance(to: target)) != finishAtTarget {
                // Reverse the order of the edge pairs, keeping each pair's left/right order.
                copy.nodes = stride(from: nodes.count - 2, through: 0, by: -2).flatMap { [nodes[$0].reversedDirection, nodes[$0 + 1].reversedDirection] }
            }
        case .fill, .raw: break   // fills choose their corner inside AreaEngine.fill
        }
        return copy
    }
    /// Where an open line or satin column really finishes sewing, once its start and end points have chosen which
    /// way it runs: the line's last node, or the middle of the column's last edge pair. Its End marker shows here,
    /// since it can only finish at an end. Nil for anything else.
    public var sewnEnd: Point? {
        guard !closed, rawStitches == nil else { return nil }
        let ordered = sewingOrder().nodes
        switch kind {
        case .run where ordered.count >= 2:
            // An end point on the line part way along: the line comes back to finish there, so the marker stays put.
            if let exit, let line = try? RunningEngine.stitches(for: sewingOrder()), RunningEngine.tail(along: line, to: exit, closed: false) != nil { return nil }
            return ordered.last!.point
        case .satin where ordered.count >= 4:
            // Part way along, the column is sewn in two halves that finish there, so the marker stays put.
            if satinEndsPartWay { return nil }
            return (ordered[ordered.count - 2].point + ordered[ordered.count - 1].point) * 0.5
        default: return nil
        }
    }
    /// True when an open satin's end point is more than 1 mm from both ends of the column, measured along its middle:
    /// the column is then sewn in two halves that meet there (see `AreaEngine.satin`).
    public var satinEndsPartWay: Bool {
        guard kind == .satin, !closed, let exit, nodes.count >= 4, nodes.count % 2 == 0 else { return false }
        let middle = stride(from: 0, to: nodes.count, by: 2).map { (nodes[$0].point + nodes[$0 + 1].point) * 0.5 }
        let place = AreaGeometry.alongPath(exit, middle)
        return place.along > 1 && place.total - place.along > 1
    }
    public func runningOutlines()->[RunObject] {
        guard rawStitches==nil else{return [self]}
        var outer=self
        if kind == .satin {outer.nodes=nodes.enumerated().filter{$0.offset%2==0}.map(\.element)+nodes.enumerated().filter{$0.offset%2==1}.map(\.element).reversed().map(\.reversedDirection);outer.closed=true}
        outer.digitizing=nil;outer.holes=nil
        var result=[outer]
        // A closed satin (a border) is a ring: its two rails become two separate loops.
        if kind == .satin && closed {
            outer.nodes=nodes.enumerated().filter{$0.offset%2==0}.map(\.element)
            var inner=outer;inner.id=UUID();inner.name=name+" inner";inner.nodes=nodes.enumerated().filter{$0.offset%2==1}.map(\.element)
            result=[outer,inner]
        }
        for (i,hole) in (holes ?? []).enumerated() {var path=outer;path.id=UUID();path.name=name+" hole \(i+1)";path.nodes=hole;path.closed=true;result.append(path)}
        return result
    }
    public var outlinePaths: [[Point]] {
        switch kind {
        case .raw:
            guard let raw=rawStitches else{return []}
            var paths:[[Point]]=[],path=[raw.start]
            for command in raw.commands {
                if command.op == .stitch {path.append(command.point)}
                else if command.op == .jump {if path.count>1{paths.append(path)};path=[command.point]}
            }
            if path.count>1{paths.append(path)};return paths
        case .run, .vector: return ([nodes]+(holes ?? [])).map{RunningEngine.flatten($0,closed:closed).flatMap{$0}}
        case .fill: return ([nodes]+(holes ?? [])).map{AreaGeometry.ring($0)}.map{$0 + Array($0.prefix(1))}
        case .satin:
            let left=nodes.enumerated().filter{$0.offset%2==0}.map(\.element),right=nodes.enumerated().filter{$0.offset%2==1}.map(\.element)
            return [RunningEngine.flatten(left,closed:closed).flatMap{$0},RunningEngine.flatten(right,closed:closed).flatMap{$0}] + stride(from:0,to:nodes.count-1,by:2).map{[nodes[$0].point,nodes[$0+1].point]}
        }
    }
    public init(name: String, nodes: [PathNode], color: ThreadColor = .palette[0]) {
        self.name = name; self.nodes = nodes; self.color = color
    }
}

public enum StitchKind: String, Codable, CaseIterable, Sendable { case run, satin, fill, vector, raw
    public var title:String {self == .raw ? "Imported stitches" : self == .vector ? "Vector · unstitched" : self == .run ? "Running" : self == .satin ? "Satin" : "Tatami Fill"}
}
public enum UnderlayStyle: String, Codable, CaseIterable, Sendable {case none, center, edge, zigzag
    /// Fills in older files: an edge run then sparse rows, in one. Opening the file splits it into Underlay 1 (edge
    /// run) and Underlay 2 (tatami) (Design.splitEdgeAndSparse).
    case edgeAndSparse
    /// Satins only: picked from the column's width each time it sews (`DigitizingSettings.autoUnderlay`).
    case auto
    /// Fills only: sparse rows across the shape.
    case tatami
    /// Satins only: a zigzag down the column and back, crossing itself in X's, for wide columns.
    case doubleZigzag
    /// Fills only: sparse rows across the shape, then a second pass of them turned 90°, so the two cross.
    case doubleTatami
    public var title:String {switch self {case .none:return "None";case .center:return "Center run";case .edge:return "Edge run";case .zigzag:return "Zigzag";case .edgeAndSparse:return "Edge + sparse fill";case .auto:return "Auto (by width)";case .tatami:return "Tatami";case .doubleZigzag:return "Double zigzag";case .doubleTatami:return "Double tatami"}}
    /// Which of a layer's own settings change its stitches, so Properties shows only those. A center run sews one
    /// stitch per rung of the column, so its length is how far apart they are; a zigzag swings from edge to edge,
    /// so only its spacing sets it. Auto uses Underlay 1's inset and spacing for whatever it picks.
    public var usesInset:Bool {[.edge,.zigzag,.doubleZigzag,.tatami,.doubleTatami,.auto].contains(self)}
    public var usesSpacing:Bool {[.zigzag,.doubleZigzag,.tatami,.doubleTatami,.auto].contains(self)}
    public var usesLength:Bool {[.center,.edge,.tatami,.doubleTatami].contains(self)}
    public var usesAngle:Bool {self == .tatami || self == .doubleTatami}
    /// `usesAngle`, for a layer of a fill or a satin: on a fill, a zigzag swings across the shape at an angle too
    /// (on a satin it follows the column).
    public func usesAngle(onFill fill:Bool)->Bool {usesAngle || (fill && self == .zigzag)}
    /// The underlay types a fill can have: Underlay 1, or Underlay 2 (which has no None; it's left out instead).
    public static let fillTypes:[UnderlayStyle]=[.none,.edge,.tatami,.doubleTatami,.zigzag]
}
/// One underlay layer as it sews: its type, how far inside the edge it runs, the spacing between its rows or
/// zigzags, its stitch length and (tatami rows) its angle.
public struct UnderlayLayer: Hashable, Sendable {
    public var style:UnderlayStyle
    public var inset:Double
    public var spacing:Double
    /// nil uses the type's starting length (`stitchLength`).
    public var length:Double?
    /// Tatami only: the rows' direction in degrees, measured from the fill's angle (90 is straight across its rows).
    public var angle:Double
    public static let defaultAngle=90.0
    /// The stitch length it sews with: its own, or 2.5 mm. A center run's starts at its spacing (one stitch per rung
    /// of the column), which is how it sewed before underlay had a length of its own.
    public var stitchLength:Double {length ?? (style == .center ? spacing : 2.5)}
}
/// How a fill lays down its thread: straight rows (tatami), rings that follow the outline inward (contour), rays
/// fanning out from a center (radial), rows that ripple (wave), one wandering line that never crosses itself (stipple),
/// a small pattern tiled across the shape (motif), a grid of X's (cross stitch), rows that open up across the shape
/// (gradient), or satin stitches straight across it from edge to edge (satin).
public enum FillStyle: String, Codable, CaseIterable, Sendable {
    case tatami, contour, radial, wave, stipple, motif, crossStitch, gradient, guided, satin
    /// False for cross stitch, whose stitches are its squares' diagonals, set by the square size alone, and satin,
    /// whose stitches reach from edge to edge.
    public var usesStitchLength: Bool { self != .crossStitch && self != .satin }
    /// The styles a newly drawn shape can start with: all but Guided, which needs a guide line drawn afterwards.
    public static let forNewShapes = allCases.filter { $0 != .guided }
    public var title: String {
        switch self { case .tatami: return "Tatami"; case .contour: return "Contour"; case .radial: return "Radial"; case .wave: return "Wave"; case .stipple: return "Stipple"; case .motif: return "Motif"; case .crossStitch: return "Cross stitch"; case .gradient: return "Gradient"; case .guided: return "Guided"; case .satin: return "Satin" }
    }
    public var summary: String {
        switch self {
        case .tatami: return "Straight rows across the shape: the classic, flattest fill."
        case .contour: return "Rings that follow the outline inward, like ripples. Good for organic shapes and letters."
        case .radial: return "Stitches fan out from a center point, like sun rays. Good for flowers, suns and round badges."
        case .wave: return "Rows that ripple in a gentle wave instead of running straight."
        case .stipple: return "One wandering line that loops through the whole shape and never crosses itself: the quilting look, or a light background texture."
        case .motif: return "A small pattern (hearts, leaves, stars…) repeated in rows across the shape: a decorative, open fill."
        case .crossStitch: return "Little X's on a square grid, like hand cross-stitch. Only whole squares inside the shape get one, so the edge steps like a real cross-stitch."
        case .gradient: return "Tatami rows that start close together and open up across the shape, from solid to sheer: for shading, or for blending one thread color into another."
        case .guided: return "Rows that bend to follow a guide line drawn over the shape, evenly spaced: for hair, feathers, petals and anything that flows."
        case .satin: return "Smooth, shiny satin stitches straight across the shape from edge to edge, at the fill angle: for leaves, petals and small shapes. Wide parts are split so no stitch is too long."
        }
    }
}
/// How a running line is sewn: plain running stitch, or one of the decorative line stitches built along it
/// (RunningStyles.swift).
public enum RunStyle: String, Codable, CaseIterable, Sendable {
    case running, zigzag, blanket, backStitch, stemStitch, motif, ripple
    // Added in file version 21 (see addedInVersionTwentyOne).
    case chain, feather, crossStitch, herringbone, ladder, candlewick
    public var title: String {
        switch self { case .running: return "Running"; case .zigzag: return "Zigzag"; case .blanket: return "Blanket"; case .backStitch: return "Back stitch"; case .stemStitch: return "Stem stitch"; case .motif: return "Motif"; case .ripple: return "Ripple"
        case .chain: return "Chain"; case .feather: return "Feather"; case .crossStitch: return "Cross stitch"; case .herringbone: return "Herringbone"; case .ladder: return "Ladder"; case .candlewick: return "Candlewick" }
    }
    /// The styles added in file version 21: a design with a line in one is saved as version 21, so older versions of
    /// the app, which can't read these names, refuse it instead.
    public static let addedInVersionTwentyOne: Set<RunStyle> = [.chain, .feather, .crossStitch, .herringbone, .ladder, .candlewick]
    public var summary: String {
        switch self {
        case .running: return "Plain running stitch along the line."
        case .zigzag: return "The needle swings from side to side along the line: a decorative edge, or a light tack-down."
        case .blanket: return "A running line with short prongs at regular spacing, like hand blanket stitch: the classic appliqué edge. On a closed shape the prongs point inward."
        case .backStitch: return "Each stitch goes forward two lengths and back one, for a solid line that looks hand-sewn."
        case .stemStitch: return "Like back stitch, but each stitch slants across the line, for a twisted rope look."
        case .motif: return "A small pattern (hearts, leaves, stars…) repeated along the line, joined by short runs."
        case .ripple: return "The line sewn again and again, each copy smaller and closer to a target point, like ripples on water: a closed shape spirals in, an open line fans out back and forth. Drag the Target dot to move where they shrink to."
        case .chain: return "Small loops one after another, each starting inside the last, like hand chain stitch."
        case .feather: return "A stem that bends a little from side to side, with an arm reaching forward and out at each bend, like hand feather stitch."
        case .crossStitch: return "A row of little X's: a zigzag out along the line, and the opposite zigzag back."
        case .herringbone: return "Slanted stitches from side to side, each crossing the last near the edge, like a woven braid."
        case .ladder: return "Two rails along the line with rungs across, sewn out along one rail and back along the other."
        case .candlewick: return "Little knots joined by a running line, like hand candlewicking. Each knot is a few tiny stitches in one spot."
        }
    }
    /// True for styles with a width across the line (and, for zigzag, blanket and motif, a spacing along it). For a
    /// motif they're its size and the gap between motifs.
    public var hasWidth: Bool { self == .zigzag || self == .blanket || self == .stemStitch || self == .motif || Self.addedInVersionTwentyOne.contains(self) }
    public var hasSpacing: Bool { self == .zigzag || self == .blanket || self == .motif || Self.addedInVersionTwentyOne.contains(self) }
    /// False for zigzag, whose stitches are set by its width and spacing alone (each one swings from one side to the
    /// other), so Properties doesn't offer a stitch length that would change nothing.
    /// Candlewick's running line between knots uses it too; the other newer styles are set by width and spacing.
    public var usesStitchLength: Bool { ![.zigzag, .chain, .feather, .crossStitch, .herringbone, .ladder].contains(self) }
}
/// The small patterns motif runs and motif fills repeat (Motifs.swift draws them).
public enum Motif: String, Codable, CaseIterable, Sendable {
    case heart, leaf, diamond, star, scallop, circle
    // Added in file version 20.
    case flower, tulip, teardrop, crescent, snowflake, sun, cloud, bow, bird, loop, wave, triangle, square, cross, pineTree, house
    public var title: String { self == .pineTree ? "Pine tree" : rawValue.prefix(1).uppercased() + rawValue.dropFirst() }
    /// The motifs added in file version 20: a design using one is saved as version 20.
    public static let addedInVersionTwenty: Set<Motif> = Set(allCases).subtracting([.heart, .leaf, .diamond, .star, .scallop, .circle])
}
/// A motif of the user's own, made from running lines with Create Motif (`Motifs.make`): its name and its stroke, in
/// the same unit box as the built-in motifs (from (0, 0) to (1, 0) along the baseline). Each object that uses it
/// keeps its own copy in its settings, so the design sews the same wherever it's opened.
public struct CustomMotif: Codable, Hashable, Identifiable, Sendable {
    public var id = UUID()
    public var name: String
    public var stroke: [Point]
    public init(name: String, stroke: [Point]) { self.name = name; self.stroke = stroke }
    public static let pointLimit = 2000
    /// False for a motif from a damaged or hand-edited file: too many points, or points so far out that motif sizes
    /// would blow up.
    public var isValid: Bool {
        !name.isEmpty && name.count <= 100 && (2...Self.pointLimit).contains(stroke.count) && stroke.allSatisfy { $0.finite && abs($0.x) <= 100 && abs($0.y) <= 100 }
    }
}
public struct DigitizingSettings: Codable, Hashable, Sendable {
    public var kind:StitchKind
    public var spacing=0.4
    public var expansion=0.2
    public var angle=45.0
    public var maximumSatin=10.0
    /// Satin columns' Maximum stitch can be as long as anyone wants (the top only keeps project files sane). Stitches
    /// longer than `longSatinStitch` get a warning instead: they can snag, and machine files can't hold a stitch much
    /// longer than 12 mm (DST: 12.1 mm), so the export splits them all at the same place.
    public static let maximumSatinRange=1.0...1000.0, longSatinStitch=12.0
    /// Underlay 1's type.
    public var underlay:UnderlayStyle {
        // A second underlay needs a first one, of a different style (the same style twice would just sew it again,
        // except a fill's tatami rows, which cross the first at another angle). Auto picks its own second underlay.
        // A new type starts with its own stitch length.
        didSet {
            if underlay != oldValue {underlayLength=nil}
            if underlay == .none || underlay == .auto || (underlay == secondUnderlay && !crossesTatami) {secondUnderlay=nil}
            if crossesTatami && oldValue != .tatami {crossFirstTatami()}
        }
    }
    /// Underlay 1's inset (how far inside the edge it runs) and spacing (between its rows or zigzags), in mm.
    public var inset=0.4
    public var underlaySpacing=1.2
    /// Underlay 1's stitch length and (tatami) angle. nil uses the type's starting values (UnderlayLayer).
    public var underlayLength:Double?
    public var underlayAngle:Double?
    /// Underlay 2: sewn after Underlay 1 and before the top stitches (e.g. a satin's center run then a zigzag, or a
    /// fill's edge run then tatami rows). nil (the default for satins, and in older files) means none.
    public var secondUnderlay:UnderlayStyle? {
        // It starts with Underlay 1's inset and spacing (which it shared before it had its own), and a new type with
        // its own stitch length.
        didSet {
            if secondUnderlay != oldValue {secondLength=nil}
            if secondUnderlay != nil {secondInset=secondInset ?? inset;secondSpacing=secondSpacing ?? underlaySpacing}
            if crossesTatami && oldValue != .tatami {crossFirstTatami()}
        }
    }
    /// Crossed tatami starts with Underlay 2's rows square to Underlay 1's (90° and 0° by default: a first guess, to
    /// tune after a sew-out), so the two don't sew the same rows.
    private mutating func crossFirstTatami() {
        let angle=(underlayAngle ?? UnderlayLayer.defaultAngle)-90;secondAngle=angle < -180 ? angle+360:angle
    }
    /// True for a fill with tatami rows as both underlays, crossing at different angles.
    public var crossesTatami:Bool {kind == .fill && underlay == .tatami && secondUnderlay == .tatami}
    /// Underlay 2's own inset, spacing, stitch length and angle, as Underlay 1's. A nil inset or spacing (older
    /// files, where both layers shared them) uses Underlay 1's.
    public var secondInset:Double?
    public var secondSpacing:Double?
    public var secondLength:Double?
    public var secondAngle:Double?
    public static let underlayLengthRange=0.5...8.0
    /// Underlay 1 or 2 (`number`) with the numbers it sews with; nil when that layer is None.
    public func underlayLayer(_ number:Int)->UnderlayLayer? {
        if number == 1 {return underlay == .none ? nil : UnderlayLayer(style:underlay,inset:inset,spacing:underlaySpacing,length:underlayLength,angle:underlayAngle ?? UnderlayLayer.defaultAngle)}
        return secondUnderlay.map{UnderlayLayer(style:$0,inset:secondInset ?? inset,spacing:secondSpacing ?? underlaySpacing,length:secondLength,angle:secondAngle ?? UnderlayLayer.defaultAngle)}
    }
    /// Changes Underlay 1's or 2's own numbers; the ones left out stay as they are.
    public mutating func setUnderlay(_ number:Int,inset:Double?=nil,spacing:Double?=nil,length:Double?=nil,angle:Double?=nil) {
        if number == 1 {
            if let inset {self.inset=inset};if let spacing {underlaySpacing=spacing}
            if let length {underlayLength=length};if let angle {underlayAngle=angle}
        } else {
            if let inset {secondInset=inset};if let spacing {secondSpacing=spacing}
            if let length {secondLength=length};if let angle {secondAngle=angle}
        }
    }
    /// The underlay layers (1 and 2) that have rows or zigzags to space (an edge or center run has none).
    public var spacedUnderlays:[Int] {[1,2].filter{underlayLayer($0)?.style.usesSpacing == true}}
    /// The underlay layers a shape sews, in order. For Auto, what it picks for a satin `width` mm wide, with Underlay
    /// 1's inset and spacing; otherwise Underlay 1 and 2. A fill's Edge + sparse from an older file sews as an edge
    /// run then tatami rows, as it always did.
    public func sewnUnderlays(width:Double=0)->[UnderlayLayer] {
        func layer(_ style:UnderlayStyle)->UnderlayLayer {UnderlayLayer(style:style,inset:inset,spacing:underlaySpacing,length:nil,angle:UnderlayLayer.defaultAngle)}
        switch underlay {
        case .auto:
            let picked=Self.autoUnderlay(width:width,stretchy:stretchyFabric == true)
            return [picked.first,picked.second].compactMap{$0}.map(layer)
        case .edgeAndSparse: return [layer(.edge),layer(.tatami)]
        default: return [underlayLayer(1),underlayLayer(2)].compactMap{$0}
        }
    }
    /// Satin only: extra pull compensation for each stitch, as a percentage of its width, on each side (on top of
    /// `expansion`), so wide parts of a column get more. nil (older files, fonts, tack-downs) means none.
    public var pullPercent:Double?
    /// 3% is a starting value, to be tuned after test sew-outs (5% made 6 mm satins sew 7 mm stitches, long enough to snag).
    public static let defaultPullPercent=3.0, pullPercentRange=0.0...20.0
    /// Fill only, for straight rows (`hasStraightRows`): how far (mm) the edges the rows run along are pulled in,
    /// because thread pushes fabric out across its stitches. nil (older files) means none.
    public var pushCompensation:Double?
    public static let pushCompensationRange=0.0...2.0
    /// Satins and running lines: the hand stitch effect (HandStitch.swift). nil means off.
    public var handStitch:HandStitch?
    /// Satin columns and satin fills: the jagged edge effect (JaggedEdge.swift). nil means off.
    public var jaggedEdge:JaggedEdge?
    /// Fills: the hand stitch effect for fills (FillHandStitch.swift). nil means off.
    public var fillHandStitch:FillHandStitch?
    /// True for fills sewn in straight rows at the fill angle (tatami, wave, gradient and satin fills without stitch
    /// angle lines): their compensation lengthens the rows at their ends, and push compensation applies.
    public var hasStraightRows:Bool {[.tatami,.wave,.gradient,.satin].contains(fillStyle ?? .tatami) && (angleLines ?? []).isEmpty}
    /// Satin only: true when the design's fabric stretches (knit, towel), so Auto underlay gives more support.
    /// Set by the fabric type; nil means a stable fabric.
    public var stretchyFabric:Bool?
    /// What Auto underlay sews for a satin whose average width is `width` mm: a center run under 2 mm, an inset edge
    /// run up to 4 mm, an edge run then a zigzag above that (common digitizing advice: center run for narrow
    /// columns, zigzag for wide ones). On stretchy fabric, columns from 2 mm get the edge run and zigzag. The 2 and
    /// 4 mm steps are starting values, to be tuned after test sew-outs.
    public static func autoUnderlay(width:Double,stretchy:Bool)->(first:UnderlayStyle,second:UnderlayStyle?) {
        if width<2 {return (.center,nil)}
        if width<4 && !stretchy {return (.edge,nil)}
        return (.edge,.zigzag)
    }
    /// True for satins converted from embroidery fonts: the satin engine skips the checks meant for hand-drawn
    /// columns (crossing or reversing rungs, rungs leaving the column, touching edges), because font designers
    /// deliberately fan and overlap stitches. nil (the default, and in older files) means the full checks.
    public var relaxedChecks:Bool?
    /// Fills only: how the rows are laid. nil (the default, and in older files) means straight tatami rows.
    public var fillStyle:FillStyle?
    /// Wave fills: the ripple's height (from crest to trough) and length, in mm. nil uses the defaults below.
    public var waveHeight:Double?
    public var waveLength:Double?
    public static let defaultWaveHeight=2.0, defaultWaveLength=12.0
    /// The wave sizes Properties offers and project files may hold, in mm.
    public static let waveHeightRange=0.5...10.0, waveLengthRange=3.0...50.0
    /// Radial fills: the point the stitches fan out from, in mm; ripple lines: the point the copies shrink toward.
    /// nil uses the middle of the shape (RunningStyles.rippleTarget for a ripple).
    public var radialCenter:Point?
    /// Ripple lines: how many times the line is sewn, each copy smaller. nil uses the default.
    public var rippleLines:Int?
    public static let defaultRippleLines=10, rippleLineRange=2...50
    /// Tatami fills: stitch angle lines (each two points, in mm) across the shape. Where there are any, the stitches
    /// run along them and turn gradually from one to the next (TurningFill.swift) instead of all at `angle`.
    public var angleLines:[[Point]]?
    /// Tatami and wave fills: where Edit Nodes draws the line showing `angle` (StitchAngleLine.swift), in mm; nil
    /// is the middle of the shape. Only where the line is drawn: it never changes the stitches.
    public var angleLineCenter:Point?
    /// Tatami and wave fills: how long (mm) that line is drawn, once an end has been dragged; nil reaches across the
    /// whole shape. Only where the line is drawn, like `angleLineCenter`.
    public var angleLineLength:Double?
    /// Running stitch only: how many times each stitch is sewn, back and forth (3 or 5 is "bean stitch", a bold
    /// line). nil (the default, and in older files) means once.
    public var runPasses:Int?
    public static let runPassChoices=[1,3,5]
    /// Bean stitch only (redwork): true sews a stitch that goes back over a stretch this line has already sewn once,
    /// not `runPasses` times, so a line the route has to cross again comes out nearly as bold as the rest instead of
    /// twice as heavy. nil (the default, and in older files) sews every stitch `runPasses` times.
    public var retraceOnce:Bool?
    /// Running lines only: the line stitch (nil, the default and in older files, means plain running stitch), and its
    /// width across the line and spacing along it in mm (nil uses the style's defaults below).
    public var runStyle:RunStyle?
    public var runWidth:Double?
    public var runSpacing:Double?
    /// Each line style's starting width and spacing (mm), and the sizes Properties offers and project files may hold.
    public static func defaultRunWidth(_ style:RunStyle)->Double {
        switch style {
        case .blanket:return 2.5
        case .stemStitch:return 1
        case .motif:return 4
        case .feather:return 4
        case .crossStitch:return 2.5
        case .herringbone,.ladder:return 3
        case .candlewick:return 1.2
        default:return 2
        }
    }
    public static func defaultRunSpacing(_ style:RunStyle)->Double {
        switch style {
        case .blanket,.herringbone:return 3
        case .motif:return 1
        case .chain:return 3.5
        case .feather,.crossStitch,.ladder:return 2.5
        case .candlewick:return 5
        default:return 1.5
        }
    }
    /// Motif runs and motif fills: which pattern (nil means hearts).
    public var motif:Motif?
    /// Motif runs and motif fills: a motif of the user's own, used instead of `motif`. nil means a built-in one.
    public var customMotif:CustomMotif?
    /// The stroke motif runs and motif fills repeat: the user's own motif, or the built-in one.
    public var motifStroke:[Point] {customMotif?.stroke ?? Motifs.stroke(motif ?? .heart)}
    /// Motif and cross stitch fills: the size of each motif or cross-stitch square, and (motif fills) the gap
    /// between motifs, in mm. nil uses the defaults below.
    public var patternSize:Double?
    public var patternGap:Double?
    public static func defaultPatternSize(_ style:FillStyle)->Double {style == .crossStitch ? 3 : 5}
    public static let defaultPatternGap=1.5, patternSizeRange=1.5...20.0, patternGapRange=0.0...10.0
    /// Tatami fills: the id of the pattern of needle holes (TatamiPattern.swift); nil is Smooth, the classic.
    public var tatamiPattern:String?
    /// Gradient fills: the row spacing where the rows start (the densest end) and where they finish, in mm.
    public var gradientStart:Double?
    public var gradientEnd:Double?
    public static let defaultGradientStart=0.4, defaultGradientEnd=2.5, gradientSpacingRange=0.2...6.0
    /// Gradient fills in a color blend: where this layer is solid, half covered and gone (ColorBlend.swift). With it,
    /// rows are spaced for even coverage between the blend's two layers instead of evenly from start to end spacing.
    public var blendFade:BlendFade?
    /// Radial and contour fills in a color blend: true when this layer is solid at the shape's edge and fades toward
    /// its middle; nil or false, solid in the middle (the center, for radial) and fading toward the edge. Guided fills
    /// in a blend: true when solid on the guide line's right side (as it was drawn); nil or false, on its left.
    public var blendFromEdge:Bool?
    /// Straight, wave and guided color blend layers: true when Spacing at start is measured across two rows, as a
    /// tatami fill's spacing is, so where the layer is solid its rows are half that apart and the blend is as dense as
    /// tatami. nil in blends made before this (rows Spacing at start apart, half as dense), which sew as they did.
    public var blendRowsPaired:Bool?
    /// The gap between a blend layer's rows where it's solid: Spacing at start, halved when measured across two rows.
    public var blendRowGap:Double {
        let start = gradientStart ?? Self.defaultGradientStart
        return blendRowsPaired == true ? start / 2 : start
    }
    /// Satin only: padding sewn lengthwise inside the column before the satin, so it stands up off the fabric.
    /// nil (the default, and in older files) means flat.
    public var raised:Bool?
    /// Smart corners (satin lines, outlines and borders): sharp corners are mitred or capped (SmartCorners.swift)
    /// instead of rounded. nil (older files too) leaves them rounded.
    public var smartCorners:Bool?
    public static let runWidthRange=0.3...10.0, runSpacingRange=0.5...10.0
    /// Stipple fills: how far apart the wandering line's neighbouring passes are, in mm (nil uses the default). It's
    /// separate from the row spacing, which fabric types set for dense fills.
    public var stippleSpacing:Double?
    public static let defaultStippleSpacing=4.0, stippleSpacingRange=1.0...10.0
    /// Satin only: on the inside of a curve, where stitches crowd together, every other stitch stops short of the
    /// inner edge. nil (older files) means off, so existing designs sew as they did; new satins start with it on.
    public var shortStitches:Bool?
    /// Satin only: stitches longer than the maximum stitch are split into shorter ones, staggered like bricks,
    /// instead of the column being refused. nil (older files) means off; new satins start with it on.
    public var autoSplit:Bool?
    /// Satin fills: the longest stitch before it's split (with Auto split, which for fills is on unless set false).
    /// nil means `defaultSatinSplit`. Satin columns use `maximumSatin` instead.
    public var satinSplit:Double?
    /// True when `spacing` for tatami, wave and guided fills is measured across two rows (from a row to the next one
    /// sewn the same way, as embroidery software usually measures it), so the rows lie half of it apart. nil (older
    /// files) measures it from one row to the next; opening such a file converts it (Design.measureSpacingAcrossTwoRows).
    public var spacingAcrossTwoRows:Bool?
    public static let defaultSatinSplit=7.0
    /// Up to `longSatinStitch` (12 mm), about the longest stitch machines sew without cutting it up.
    public static let satinSplitRange=3.0...12.0
    /// Fills only: leave out the area that shapes sewn after this one cover (OverlapCutout.swift). nil (the default)
    /// means off: the whole fill sews.
    public var cutOutOverlaps:Bool?
    /// Guided fills: the path of the guide line the rows follow, in mm. It's copied from the fill's guide line (an
    /// unstitched line whose `guideFor` is this fill) after every edit (Design.syncGuides), and kept if that line is
    /// deleted, so the fill still sews the same way.
    public var guideLine:[Point]?
    public init(kind:StitchKind) {
        self.kind=kind;spacingAcrossTwoRows=true;underlay=kind == .vector ? .none : kind == .fill ? .edge : kind == .satin ? .auto : .center
        if kind == .fill {secondUnderlay = .tatami;secondInset=inset;secondSpacing=underlaySpacing}   // an edge run, then tatami rows
        if kind == .satin {shortStitches=true;autoSplit=true;pullPercent=Self.defaultPullPercent}
    }
    /// Settings for an outline turned into a fill (Fill in Properties): a fresh fill, except that an outline imported
    /// from an SVG gradient keeps its gradient style and angle, so the fill fades the way the artwork did.
    public static func fill(from outline:DigitizingSettings?) -> DigitizingSettings {
        var settings=DigitizingSettings(kind:.fill)
        if let outline,outline.kind == .vector,outline.fillStyle == .gradient {settings.fillStyle = .gradient;settings.angle=outline.angle}
        return settings
    }
}

public struct Hoop: Codable, Hashable, Sendable {
    public var width = 100.0
    public var height = 100.0
    public var oval = false
    /// The hoop preset this size came from (a `HoopPreset.id`, like "Brother 5 × 7 in"); nil for a custom size.
    /// Optional so projects saved before hoop presets open unchanged.
    public var name: String?
    public init() {}
    public init(width: Double, height: Double, oval: Bool = false, name: String? = nil) {
        self.width = width; self.height = height; self.oval = oval; self.name = name
    }
    public func contains(_ p: Point, tolerance: Double = 0) -> Bool {
        guard width > 0, height > 0, p.finite else { return false }
        if oval { return pow(p.x / (width / 2 + tolerance), 2) + pow(p.y / (height / 2 + tolerance), 2) <= 1.0000001 }
        return abs(p.x) <= width / 2 + tolerance && abs(p.y) <= height / 2 + tolerance
    }
}

/// The part of a reference picture that shows after cropping, as shares (0…1) of the whole picture's width and height,
/// measured from its own left and bottom edges.
public struct ArtworkCrop: Codable, Equatable, Sendable {
    public var left: Double, bottom: Double, right: Double, top: Double
    public init(left: Double, bottom: Double, right: Double, top: Double) { self.left = left; self.bottom = bottom; self.right = right; self.top = top }
    public static let whole = ArtworkCrop(left: 0, bottom: 0, right: 1, top: 1)
}

public struct Artwork: Codable, Equatable, Sendable {
    public var data: Data
    public var name: String
    public var center = Point(0, 0)
    public var width: Double
    public var height: Double
    public var opacity = 0.4
    public var visible = true
    /// Where the picture sits in the sewing order (ArtworkLayer.swift): how many objects, from the first sewn, are
    /// drawn under it. Nil (older files) is 0: under everything. It's only how the canvas draws; nothing is sewn.
    public var layer: Int?
    public init(data: Data, name: String, width: Double, height: Double) {
        self.data = data; self.name = name; self.width = width; self.height = height
    }
    /// Where the image's own rightward and upward directions point on the canvas, as two arrows (nil means plain:
    /// right (1, 0) and up (0, 1)). Turning, flipping and skewing the image change these arrows; `width` and
    /// `height` stay the image's own size. Like the rest of the artwork they never change the stitches, so older
    /// versions can safely ignore them (they show the image plain).
    public var xAxis: Point?
    public var yAxis: Point?
    /// The part of the picture that shows, or nil for all of it. `width`, `height` and `center` are always the shown
    /// part's, so moving, sizing, turning and skewing work on what you see. The rest is kept, for `uncropped`. Older
    /// versions show the whole picture, the size of the shown part.
    public var crop: ArtworkCrop?
    /// The image's two arrows, plain when they aren't set.
    public var axes: (x: Point, y: Point) { (xAxis ?? Point(1, 0), yAxis ?? Point(0, 1)) }
    /// True once the image has been turned, flipped or skewed.
    public var isTransformed: Bool { xAxis != nil || yAxis != nil }
    /// A point in the image's own frame (mm from its center, along its own right and up) → where it is on the canvas.
    public func place(_ local: Point) -> Point { let a = axes; return center + a.x * local.x + a.y * local.y }
    /// The reverse of `place`: a point on the canvas → the image's own frame. It undoes the two arrows by solving
    /// center + x·xAxis + y·yAxis = point for x and y.
    public func local(_ point: Point) -> Point {
        let a = axes, d = point - center, det = a.x.x * a.y.y - a.y.x * a.x.y
        guard abs(det) > 1e-12 else { return Point(0, 0) }
        return Point((d.x * a.y.y - d.y * a.y.x) / det, (a.x.x * d.y - a.x.y * d.x) / det)
    }
    /// The image's corners in millimeters, in order: its own bottom-left, bottom-right, top-right, top-left.
    public var corners: [Point] {
        let w = width / 2, h = height / 2
        return [Point(-w, -h), Point(w, -h), Point(w, h), Point(-w, h)].map(place)
    }
    /// The smallest level box round the image on the canvas.
    public var bounds: (min: Point, max: Point) {
        let c = corners
        return (Point(c.map(\.x).min()!, c.map(\.y).min()!), Point(c.map(\.x).max()!, c.map(\.y).max()!))
    }
    /// The image with `map` (a turn, flip or lean about its center, on the canvas) applied to its arrows. Arrows
    /// that come back to plain (four quarter turns, say) are cleared.
    private func mapped(_ map: (Point) -> Point) -> Artwork {
        var result = self, a = axes
        a = (map(a.x), map(a.y))
        let plain = a.x.distance(to: Point(1, 0)) < 1e-9 && a.y.distance(to: Point(0, 1)) < 1e-9
        result.xAxis = plain ? nil : a.x; result.yAxis = plain ? nil : a.y
        return result
    }
    /// The image turned by `degrees` (positive is counterclockwise) about its center.
    public func rotated(by degrees: Double) -> Artwork {
        let radians = degrees * .pi / 180, c = cos(radians), s = sin(radians)
        return mapped { Point($0.x * c - $0.y * s, $0.x * s + $0.y * c) }
    }
    /// The image mirrored about its center: left to right, or (`horizontally` false) top to bottom.
    public func flipped(horizontally: Bool) -> Artwork { mapped { horizontally ? Point(-$0.x, $0.y) : Point($0.x, -$0.y) } }
    /// The image leaned by `degrees` about its center, as `Design.skew` leans objects: sideways (positive leans the
    /// top to the right) or, `vertical`, up and down (positive lifts the right side).
    public func skewed(by degrees: Double, vertical: Bool = false) -> Artwork {
        let slant = tan(degrees * .pi / 180)
        return mapped { vertical ? Point($0.x, $0.y + $0.x * slant) : Point($0.x + $0.y * slant, $0.y) }
    }
    /// The image cropped to the box with corners `a` and `b` (canvas mm), measured along the image's own sides and
    /// clipped to it: the part inside stays exactly where it was. Nil when the box is under 1 mm either way.
    public func cropped(from a: Point, to b: Point) -> Artwork? {
        let p = local(a), q = local(b), w = width / 2, h = height / 2
        let low = Point(max(-w, min(p.x, q.x)), max(-h, min(p.y, q.y))), high = Point(min(w, max(p.x, q.x)), min(h, max(p.y, q.y)))
        guard high.x - low.x >= 1, high.y - low.y >= 1 else { return nil }
        // The box as shares of the whole picture: the shown part spans `shown`, and the box a share of that.
        let shown = crop ?? .whole, spanX = shown.right - shown.left, spanY = shown.top - shown.bottom
        func across(_ x: Double) -> Double { shown.left + (x / width + 0.5) * spanX }
        func up(_ y: Double) -> Double { shown.bottom + (y / height + 0.5) * spanY }
        var result = self
        let kept = ArtworkCrop(left: across(low.x), bottom: up(low.y), right: across(high.x), top: up(high.y))
        result.crop = kept == .whole ? nil : kept
        result.width = high.x - low.x; result.height = high.y - low.y
        result.center = place((low + high) * 0.5)
        return result
    }
    /// The whole picture again, at the same scale, with the part that was shown staying where it was.
    public var uncropped: Artwork {
        guard let crop else { return self }
        let fullWidth = width / (crop.right - crop.left), fullHeight = height / (crop.top - crop.bottom)
        // The whole picture's middle, measured from the shown part's middle along its own sides.
        let middle = Point((0.5 - (crop.left + crop.right) / 2) * fullWidth, (0.5 - (crop.bottom + crop.top) / 2) * fullHeight)
        var result = self
        result.center = place(middle); result.width = fullWidth; result.height = fullHeight; result.crop = nil
        return result
    }
    /// The image back to plain: not turned, flipped or skewed, at the same center and size.
    public var straightened: Artwork { var result = self; result.xAxis = nil; result.yAxis = nil; return result }

    /// The image after a drag from `start` to `point` (millimeters): corner -1 moves it; corner 0…3 resizes it from
    /// that corner while the opposite corner stays still. Resizing keeps the proportions, following whichever
    /// direction grew more, unless `free` (Shift) lets it stretch. It never gets smaller than 2 mm. A turned or
    /// skewed image resizes along its own sides.
    public func adjusted(corner: Int, from start: Point, to point: Point, free: Bool) -> Artwork {
        var result = self
        guard corner >= 0 else { result.center = center + (point - start); return result }
        // Worked out in the image's own frame, where its sides are level and upright.
        let w = width / 2, h = height / 2, own = [Point(-w, -h), Point(w, -h), Point(w, h), Point(-w, h)]
        let anchor = own[(corner + 2) % 4], dragged = own[corner], target = local(point)
        let signX: Double = dragged.x > anchor.x ? 1 : -1, signY: Double = dragged.y > anchor.y ? 1 : -1
        var newWidth = max(2, (target.x - anchor.x) * signX), newHeight = max(2, (target.y - anchor.y) * signY)
        if !free {
            let scale = max(newWidth / width, newHeight / height)
            newWidth = width * scale; newHeight = height * scale
            if min(newWidth, newHeight) < 2 { let grow = 2 / min(newWidth, newHeight); newWidth *= grow; newHeight *= grow }
        }
        result.width = newWidth; result.height = newHeight
        result.center = place(Point(anchor.x + signX * newWidth / 2, anchor.y + signY * newHeight / 2))
        return result
    }
    /// The image after one of its rotate and skew handles is dragged from `start` to `point` (millimeters). A corner
    /// (0…3, as in `corners`) turns it about its center by the angle the pointer swung through. A side (4 bottom,
    /// 5 right, 6 top, 7 left, its own sides) leans it along that side, up to 60°, while the opposite side stays
    /// still. The angle is rounded to `step` degrees and returned too, for the status line.
    public func turned(handle: Int, from start: Point, to point: Point, step: Double = 1) -> (artwork: Artwork, degrees: Double) {
        func rounded(_ degrees: Double) -> Double { (degrees / step).rounded() * step }
        if handle < 4 {
            let swung = (atan2(point.y - center.y, point.x - center.x) - atan2(start.y - center.y, start.x - center.x)) * 180 / .pi
            let degrees = rounded(remainder(swung, 360))   // remainder keeps it within -180…180
            return (rotated(by: degrees), degrees)
        }
        // In the image's own frame: the bottom or top side slides sideways, the right or left side up and down.
        let sideways = handle == 4 || handle == 6
        let anchor = sideways ? (handle == 6 ? -height / 2 : height / 2) : (handle == 5 ? -width / 2 : width / 2)
        let reach = sideways ? (handle == 6 ? height : -height) : (handle == 5 ? width : -width)   // anchor to the dragged side
        let from = local(start), to = local(point)
        let degrees = min(60, max(-60, rounded(atan(((sideways ? to.x - from.x : to.y - from.y)) / reach) * 180 / .pi)))
        let slant = tan(degrees * .pi / 180), a = axes
        // Leaning the own frame by the slant keeps the anchor side still: one arrow tips by the slant times the
        // other, and the center slides by half the lean.
        var result = self
        if sideways { result.yAxis = a.y + a.x * slant; result.xAxis = a.x; result.center = center - a.x * (anchor * slant) }
        else { result.xAxis = a.x + a.y * slant; result.yAxis = a.y; result.center = center - a.y * (anchor * slant) }
        if degrees == 0 { result = self }
        return (result, degrees)
    }
}

public struct Design: Codable, Equatable, Sendable {
    public static let engineVersion = "digitize-3"   // 3: travel runs join fill and satin sections inside the shape
    public var schemaVersion = 4
    public var engineVersion = Self.engineVersion
    public var hoop = Hoop()
    public var objects: [RunObject] = []
    public var artwork: Artwork?
    public var cachedPlan: StitchPlan?
    /// The fabric shown inside the hoop, as 0xRRGGBB; nil uses the default linen. Preview only: it never
    /// changes stitches or exports, so older versions can safely ignore it.
    public var fabricColor: Int?
    /// What the design will be sewn on (FabricPresets.swift); nil (older files) means woven. It sets starting values
    /// for new shapes and names the stabilizer on the worksheet; the stitches come from each shape's own settings.
    public var fabricType: FabricType?
    /// The basting box's margin in mm, or nil when it's off (FabricHolding.swift). It changes the stitches, so a
    /// design using it is saved as schema 5.
    public var basting: Double?
    /// How far (mm) the next object must start from the end of one whose trim is "When far" for the thread to be cut
    /// there; nil means `defaultTrimDistance`.
    public var trimDistance: Double?
    public static let defaultTrimDistance = 3.0
    public static let trimDistances = 0.5...20.0
    /// Connectors (Connectors.swift), each nil for the default: how far a move must be for "When far" ties
    /// (`defaultTieDistance`), how many tie stitches lock the thread and how long they are (one of 0.6 mm), and the
    /// stitch length of run connectors.
    public var tieDistance: Double?
    public var tieCount: Int?
    public var tieLength: Double?
    public var runConnectorLength: Double?
    /// Guide lines dragged out of the rulers (Guide.swift), or nil for none. Like the fabric color they never change
    /// the stitches, so older versions can safely ignore them.
    public var guides: [Guide]?
    /// The design's palette: the threads kept at hand for it, in order (ThreadPalette.swift). nil (older files, and
    /// new designs until it's changed) means the eight basic colors. Like the guides it never changes the stitches,
    /// so older versions can safely ignore it.
    public var palette: [ThreadColor]?
    /// The hoopings that sew a design bigger than the hoop (MultiHooping.swift), or nil to sew it in one hooping.
    /// It decides what each machine file holds, so a design using it is saved as version 7.
    public var multiHooping: MultiHooping?
    public init() {}
    /// The IDs of every object in the same outermost group as `id` (just `id` itself when it isn't grouped).
    public func groupMembers(of id: UUID) -> Set<UUID> {
        guard let group = objects.first(where: { $0.id == id })?.topGroup else { return [id] }
        return Set(objects.filter { $0.topGroup == group }.map(\.id))
    }
    /// The groups `id` is in, from the outermost in, each as its members' IDs, then `id` on its own: what a click
    /// selects and then each Option-click on the same object (stepping one group in each time). [[id]] when it
    /// isn't grouped.
    public func groupLevels(of id: UUID) -> [Set<UUID>] {
        guard let object = objects.first(where: { $0.id == id }), let own = object.groupID else { return [[id]] }
        // Each group the object is in, outermost first; an object is in group g when it's its own group or one around it.
        let chain = Array((object.outerGroups ?? []).reversed()) + [own]
        return chain.map { g in Set(objects.filter { $0.groupID == g || ($0.outerGroups ?? []).contains(g) }.map(\.id)) } + [[id]]
    }
    /// Groups the objects in `ids` together. A whole group among them (every object of its outermost group) is
    /// wrapped as it is, so it comes back when the new group is ungrouped; an object on its own, or one taken out of
    /// part of a group, joins the new group directly (leaving its old group).
    public mutating func groupObjects(_ ids: Set<UUID>) {
        let group = UUID()
        for i in objects.indices where ids.contains(objects[i].id) {
            if let top = objects[i].topGroup, objects.allSatisfy({ $0.topGroup != top || ids.contains($0.id) }) {
                objects[i].outerGroups = (objects[i].outerGroups ?? []) + [group]
            } else {
                objects[i].groupID = group; objects[i].outerGroups = nil
            }
        }
    }
    /// Takes the outermost group off every object grouped with something in `ids`, giving back the groups inside it.
    /// Lettering stays one object: a lettering's own group (its letters) isn't taken apart (Break Apart does that).
    /// A monogram's parts, ungrouped, become plain shapes; so do a branch's, which then sew separately again.
    /// `ungrouped` is false when nothing was grouped; `hadMonogram` when a monogram became plain shapes.
    @discardableResult
    public mutating func ungroupObjects(_ ids: Set<UUID>) -> (ungrouped: Bool, hadMonogram: Bool) {
        let chosen = objects.filter { ids.contains($0.id) }
        let letteringGroups = Set(chosen.filter { $0.lettering != nil && $0.outerGroups == nil }.compactMap(\.groupID))
        let groups = Set(chosen.compactMap(\.topGroup)).subtracting(letteringGroups)
        guard !groups.isEmpty else { return (false, false) }
        var hadMonogram = false
        for i in objects.indices where objects[i].topGroup.map(groups.contains) == true {
            if var outer = objects[i].outerGroups {
                outer.removeLast(); objects[i].outerGroups = outer.isEmpty ? nil : outer
            } else {
                objects[i].groupID = nil; objects[i].branchID = nil
                if objects[i].monogram != nil { objects[i].monogram = nil; hadMonogram = true }
            }
        }
        return (true, hadMonogram)
    }
    /// Display names for groups with at least two members: "Group A", "Group B"… in sewing order.
    public var groupLabels: [UUID: String] {
        var counts: [UUID: Int] = [:], order: [UUID] = []
        for group in objects.compactMap(\.topGroup) { if counts[group] == nil { order.append(group) }; counts[group, default: 0] += 1 }
        var labels: [UUID: String] = [:]
        for (index, group) in order.filter({ counts[$0]! >= 2 }).enumerated() {
            let letters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ")
            labels[group] = "Group " + (index < 26 ? String(letters[index]) : String(index + 1))
        }
        return labels
    }
    /// True when any digitized node has Bézier handles.
    public var usesHandles: Bool {
        objects.contains { $0.rawStitches == nil && ($0.nodes.contains(where: \.hasHandles) || ($0.holes ?? []).contains { $0.contains(where: \.hasHandles) }) }
    }
    /// Projects using handles or start/end points are saved as schema 5, so older versions refuse them
    /// instead of silently ignoring data that changes the stitches.
    /// Closed satins (borders) count too: an older version would sew them with their last span missing.
    /// So do contour, radial and wave fills: an older version would sew them as straight rows. And satins with a
    /// second underlay, Auto underlay or compensation by width, which an older version would leave out.
    /// True when a design uses something added in file version 6 (line stitch styles; stipple, motif, cross stitch,
    /// gradient and guided fills, and guide lines; raised satin), so it's saved
    /// as version 6 and older versions of the app, which would sew those as plain stitches, refuse it instead.
    public var needsSchemaSix: Bool {
        objects.contains { ($0.kind == .run && ($0.settings.runStyle ?? .running) != .running)
            || $0.lettering.map { $0.letterSpacing != nil || !($0.letterOffsets ?? [:]).isEmpty || $0.entry != nil || $0.exit != nil || $0.shape == .onLine } == true
            || ($0.kind == .fill && [.stipple, .motif, .crossStitch, .gradient, .guided, .satin].contains($0.settings.fillStyle ?? .tatami)) || ($0.kind == .satin && $0.settings.raised == true)
            || ($0.kind == .fill && $0.settings.tatamiPattern != nil)
            || $0.guideFor != nil }
    }
    /// True when a design is sewn in several hoopings, so it's saved as version 7 and older versions of the app,
    /// which would try to sew it in one hooping, refuse it instead.
    public var needsSchemaSeven: Bool { multiHooping != nil }
    /// True when a design uses underlay added in file version 8 (a fill's Underlay 2 or tatami underlay; an
    /// underlay's own stitch length or angle; an Underlay 2 inset or spacing apart from Underlay 1's), so it's saved
    /// as version 8 and older versions of the app, which would sew it differently, refuse it instead.
    public var needsSchemaEight: Bool {
        objects.contains { object in
            guard object.kind == .fill || object.kind == .satin, let s = object.digitizing else { return false }
            return [s.underlay, s.secondUnderlay].contains { $0 == .tatami || $0 == .doubleZigzag } || (object.kind == .fill && s.secondUnderlay != nil)
                || s.underlayLength != nil || s.underlayAngle != nil || s.secondLength != nil || s.secondAngle != nil
                || (s.secondUnderlay != nil && ((s.secondInset ?? s.inset) != s.inset || (s.secondSpacing ?? s.underlaySpacing) != s.underlaySpacing))
        }
    }
    /// True when a design has lettering bent by an envelope, added in file version 9, so it's saved as version 9 and
    /// older versions of the app, which would lose the envelope the next time the text is edited, refuse it instead.
    public var needsSchemaNine: Bool { objects.contains { $0.lettering?.envelope != nil } }
    /// True when a design has fills with push compensation (added in file version 12), so it's saved as version 12
    /// and older versions of the app, which would sew those fills' sides where they were drawn, refuse it instead.
    public var needsSchemaTwelve: Bool { objects.contains { $0.kind == .fill && ($0.settings.pushCompensation ?? 0) > 0 } }
    /// True when a design has satins or running lines with hand stitch (added in file version 13), so it's saved as
    /// version 13 and older versions of the app, which would sew them plain, refuse it instead.
    public var needsSchemaThirteen: Bool { objects.contains { $0.digitizing?.handStitch != nil } }
    /// True when a design has motif runs or fills with a motif of the user's own (added in file version 14), so it's
    /// saved as version 14 and older versions of the app, which would sew hearts instead, refuse it instead.
    public var needsSchemaFourteen: Bool { objects.contains { $0.digitizing?.customMotif != nil } }
    /// True when a design has satins with a jagged edge (added in file version 15), so it's saved as version 15 and
    /// older versions of the app, which would sew smooth edges, refuse it instead.
    public var needsSchemaFifteen: Bool { objects.contains { $0.digitizing?.jaggedEdge != nil } }
    /// True when a design has copies along a line (added in file version 16), so it's saved as version 16 and older
    /// versions of the app, which would lose the link between the copies and their line, refuse it instead.
    public var needsSchemaSixteen: Bool { objects.contains { $0.lineRepeat != nil || $0.repeatCopy != nil } }
    /// Schema 17 marks projects with color blends, so older versions refuse them instead of losing the link.
    public var needsSchemaSeventeen: Bool { objects.contains { $0.blendOf != nil || $0.digitizing?.blendFade != nil } }
    /// Schema 19 marks projects with wave, radial, contour or guided color blends, so older versions (which only blend gradient
    /// fills) refuse them instead of sewing them as whole fills on top of each other, and blends whose rows are spaced
    /// across two rows (`blendRowsPaired`), which older versions would sew half as dense.
    public var needsSchemaNineteen: Bool {
        objects.contains { $0.digitizing?.blendFade != nil && ([.wave, .radial, .contour, .guided].contains($0.digitizing?.fillStyle) || $0.digitizing?.blendRowsPaired == true) }
    }
    /// Schema 20 marks projects with a tatami fill on one of the patterns added in version 20 (Rain, Hills, Wood grain…),
    /// a motif line or fill on one of the motifs added then (Flower, Sun, House…), or a monogram with one of the
    /// ornaments or borders added then (Hearts, Laurel, Hexagon…), so older versions, which don't know those names,
    /// refuse them instead.
    public var needsSchemaTwenty: Bool {
        objects.contains { ($0.kind == .fill && $0.settings.tatamiPattern.map(TatamiPattern.addedInVersionTwenty.contains) == true)
            || $0.digitizing?.motif.map(Motif.addedInVersionTwenty.contains) == true
            || $0.monogram.map { MonogramOrnament.addedInVersionTwenty.contains($0.ornament) || MonogramBorder.addedInVersionTwenty.contains($0.border) } == true }
    }
    /// Schema 25 marks projects with groups inside groups, so older versions (which would flatten them, or not keep
    /// the groups around a group) refuse them instead. (Not 23: versions 0.13 and 0.14 already accept 23.)
    public var needsSchemaTwentyFive: Bool { objects.contains { !($0.outerGroups ?? []).isEmpty } }
    /// Schema 22 marks projects with a fill sewn with hand stitch, so older versions (which would sew it neat)
    /// refuse them instead.
    public var needsSchemaTwentyTwo: Bool { objects.contains { $0.digitizing?.fillHandStitch != nil } }
    /// Schema 24 marks projects with a bean line that sews its retraced stretches once (redwork), so older versions
    /// (which would sew them as bean too) refuse them instead. (23 is unused; groups inside groups are 25.)
    public var needsSchemaTwentyFour: Bool { objects.contains { $0.kind == .run && $0.digitizing?.retraceOnce == true } }
    /// Schema 21 marks projects with a tatami fill on a picture pattern (Diamonds, Hearts…) or a line in one of the
    /// line styles added then (Chain, Feather…), so older versions, which don't know those names, refuse them instead.
    public var needsSchemaTwentyOne: Bool {
        objects.contains { ($0.kind == .fill && $0.settings.tatamiPattern.map(TatamiPattern.addedInVersionTwentyOne.contains) == true)
            || ($0.kind == .run && $0.settings.runStyle.map(RunStyle.addedInVersionTwentyOne.contains) == true) }
    }
    /// Schema 18 marks projects with fills on double tatami or zigzag underlay, so older versions (which don't sew
    /// those on fills) refuse them instead.
    public var needsSchemaEighteen: Bool {
        objects.contains { object in
            guard object.kind == .fill, let s = object.digitizing else { return false }
            return [s.underlay, s.secondUnderlay].contains { $0 == .doubleTatami || $0 == .zigzag }
        }
    }
    /// True when a design has satins with smart corners (added in file version 10) that actually have a sharp corner,
    /// so it's saved as version 10 and older versions of the app, which would sew those corners fanned round the seam,
    /// refuse it instead. A satin with the setting but no sharp corner sews the same in older versions.
    public var needsSchemaTen: Bool {
        objects.contains { object in
            guard object.kind == .satin, object.settings.smartCorners == true else { return false }
            let pairs = stride(from: 0, to: object.nodes.count - 1, by: 2).map { (object.nodes[$0].point, object.nodes[$0 + 1].point) }
            return !SmartCorners.corners(pairs, closed: object.closed).isEmpty
        }
    }
    public var needsSchemaFive: Bool { usesHandles || basting != nil || objects.contains { $0.branchID != nil || $0.stitchEdits != nil || $0.entry != nil || $0.exit != nil || ($0.kind == .satin && ($0.closed || $0.settings.relaxedChecks == true)) || ($0.kind == .fill && ($0.settings.fillStyle ?? .tatami) != .tatami) || ($0.kind == .run && ($0.settings.runPasses ?? 1) > 1) || ($0.kind == .satin && ($0.settings.shortStitches == true || $0.settings.autoSplit == true)) || ($0.kind == .fill && ($0.settings.cutOutOverlaps == true || !($0.settings.angleLines ?? []).isEmpty)) || ($0.kind == .satin && ($0.settings.secondUnderlay != nil || $0.settings.underlay == .auto || $0.settings.pullPercent != nil)) } }
    public static func sample() -> Self {
        var design = Self()
        var border = RunObject(name: "Patch outline", nodes: [Point(-30, -23), Point(30, -23), Point(30, 23), Point(-30, 23)].map { PathNode($0) })
        border.closed = true
        let mountain = RunObject(name: "Mountain trail", nodes: [Point(-24, -12), Point(-8, 14), Point(3, -2), Point(13, 10), Point(25, -12)].map { PathNode($0) }, color: .palette[1])
        let arc = RunObject(name: "Curved horizon", nodes: [PathNode(.init(-25, -16)), PathNode(.init(0, -11), smooth: true), PathNode(.init(25, -16))], color: .palette[2])
        design.objects = [border, mountain, arc]
        return design
    }
    public static func stitchSampler() -> Self {
        var design=Self()
        var fill=RunObject(name:"Tatami patch · hole",nodes:[Point(-30,-25),Point(30,-25),Point(30,25),Point(-30,25)].map{PathNode($0)},color:.palette[0])
        fill.digitizing=DigitizingSettings(kind:.fill);fill.stitchLength=3;fill.closed=true
        fill.holes=[[Point(-8,-6),Point(8,-6),Point(8,6),Point(-8,6)].map{PathNode($0)}]
        var satin=RunObject(name:"Satin ribbon",nodes:[Point(-25,32),Point(-25,37),Point(0,30),Point(0,36),Point(25,33),Point(25,38)].map{PathNode($0,smooth:true)},color:.palette[1])
        satin.digitizing=DigitizingSettings(kind:.satin)
        design.objects=[fill,satin];return design
    }

    /// Reject corrupt or unreasonable input before it reaches the renderer or generator.
    public func validate() throws {
        guard (1...25).contains(schemaVersion) else { throw DesignError.invalid("This project uses an unsupported file version.") }
        guard hoop.width.isFinite, hoop.height.isFinite, (1...1000).contains(hoop.width), (1...1000).contains(hoop.height), (hoop.name?.count ?? 0) <= 100 else { throw DesignError.invalid("Hoop dimensions must be between 1 and 1,000 mm.") }
        guard objects.count <= 10_000, Set(objects.map(\.id)).count == objects.count else { throw DesignError.invalid("The object list is invalid or too large.") }
        guard basting.map(Self.bastingMargins.contains) ?? true else { throw DesignError.invalid("The basting box margin must be between 0 and 20 mm.") }
        guard trimDistance.map(Self.trimDistances.contains) ?? true else { throw DesignError.invalid("The trim distance must be between 0.5 and 20 mm.") }
        try validateConnectors()
        guard (guides ?? []).count <= Guide.limit, (guides ?? []).allSatisfy({ $0.position.isFinite && abs($0.position) <= 10_000 }) else { throw DesignError.invalid("The guide lines are invalid or too many.") }
        guard (palette ?? []).count <= Self.paletteLimit, (palette ?? []).allSatisfy(\.isValid) else { throw DesignError.invalid("The design's thread palette is invalid or too long.") }
        guard multiHooping.map({ $0.hoopings.count <= MultiHooping.limit && $0.hoopings.allSatisfy { $0.center.finite && abs($0.center.x) <= 10_000 && abs($0.center.y) <= 10_000 } }) ?? true else { throw DesignError.invalid("The hoopings are invalid or too many.") }
        guard objects.reduce(0, { $0 + $1.allNodes.count }) <= 100_000 else { throw DesignError.invalid("The design has more than 100,000 points, the most one design can hold.") }
        for object in objects {
            if let edits = object.stitchEdits {
                guard edits.sections.count <= 10_000, edits.sections.reduce(0, { $0 + $1.points.count }) <= 1_000_000,
                      edits.sections.allSatisfy({ $0.points.allSatisfy { $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 } }) else { throw DesignError.invalid("\(object.name) has invalid edited stitches.") }
            }
            guard (0.3...10).contains(object.stitchLength), object.nodes.count <= 100_000,
                  object.allNodes.allSatisfy({ node in [node.point, node.inHandle, node.outHandle].allSatisfy { $0.map { $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 } ?? true } }) else {
                throw DesignError.invalid("Invalid geometry or stitch length in \(object.name).")
            }
            guard object.lettering?.path.map({ path in path.count <= 20_000 && path.allSatisfy { $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 } }) ?? true else {
                throw DesignError.invalid("Invalid lettering line in \(object.name).")
            }
            if let envelope = object.lettering?.envelope {
                guard envelope.top.count == 3, envelope.bottom.count == 3, (envelope.top + envelope.bottom).allSatisfy({ $0.isFinite && LetteringEnvelope.moves.contains($0) }),
                      (envelope.box ?? []).count <= 2, (envelope.box ?? []).allSatisfy({ $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 }) else {
                    throw DesignError.invalid("Invalid lettering envelope in \(object.name).")
                }
            }
            guard [object.entry, object.exit].allSatisfy({ $0.map { $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 } ?? true }) else {
                throw DesignError.invalid("Invalid start or end point in \(object.name).")
            }
            guard DigitizingSettings.runPassChoices.contains(object.settings.runPasses ?? 1) else { throw DesignError.invalid("Invalid number of running stitch passes in \(object.name).") }
            guard object.settings.runWidth.map(DigitizingSettings.runWidthRange.contains) ?? true, object.settings.runSpacing.map(DigitizingSettings.runSpacingRange.contains) ?? true,
                  object.settings.stippleSpacing.map(DigitizingSettings.stippleSpacingRange.contains) ?? true,
                  object.settings.rippleLines.map(DigitizingSettings.rippleLineRange.contains) ?? true,
                  object.settings.radialCenter.map({ $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 }) ?? true,
                  object.settings.tatamiPattern.map({ TatamiPattern.named($0) != nil }) ?? true,
                  object.settings.patternSize.map(DigitizingSettings.patternSizeRange.contains) ?? true, object.settings.patternGap.map(DigitizingSettings.patternGapRange.contains) ?? true,
                  [object.settings.gradientStart, object.settings.gradientEnd].allSatisfy({ $0.map(DigitizingSettings.gradientSpacingRange.contains) ?? true }),
                  object.settings.blendFade?.isValid ?? true else { throw DesignError.invalid("Invalid line stitch or pattern size in \(object.name).") }
            guard object.color.isValid else{throw DesignError.invalid("Invalid thread color.")}
            if let raw=object.rawStitches {
                guard object.nodes.isEmpty,(object.holes ?? []).isEmpty,object.digitizing==nil,MachineFormat(rawValue:raw.sourceFormat) != nil,
                      !object.tieIn,!object.tieOut,!object.closed,raw.commands.count<=100000 else{throw DesignError.invalid("Invalid imported stitch block.")}
                var previous=raw.start
                for command in raw.commands {
                    guard [.stitch,.jump,.trim,.stop].contains(command.op) else{throw DesignError.invalid("Invalid control in imported stitch block.")}
                    if command.op == .trim || command.op == .stop {guard command.point.distance(to:previous)<0.00001 else{throw DesignError.invalid("Imported control position is invalid.")}}
                    previous=command.point
                }
            } else if object.kind == .raw {throw DesignError.invalid("Imported stitch data is missing.")}
            if object.kind == .vector {
                guard object.allNodes.count<=2000,(object.holes?.count ?? 0)<=100 else{throw DesignError.invalid("Vector outline is too complex.")}
            }
            if let motif=object.digitizing?.customMotif {
                guard object.kind == .run || object.kind == .fill,motif.isValid else{throw DesignError.invalid("Invalid motif in \(object.name).")}
            }
            if let hand=object.digitizing?.handStitch {
                guard object.kind == .run || object.kind == .satin,hand.isValid else{throw DesignError.invalid("Invalid hand stitch settings in \(object.name).")}
            }
            // A fill keeps its jagged edge when its style changes from satin (it only sews with satin), so any fill may have one.
            if let spec=object.lineRepeat {
                guard object.kind == .vector,object.guideFor == spec.id,spec.isValid else{throw DesignError.invalid("Invalid copies along a line in \(object.name).")}
            }
            if let outer=object.outerGroups {
                guard object.groupID != nil,!outer.isEmpty,Set(outer).count == outer.count,!outer.contains(object.groupID!) else{throw DesignError.invalid("Invalid groups in \(object.name).")}
            }
            if let hand=object.digitizing?.fillHandStitch {
                guard object.kind == .fill,hand.isValid else{throw DesignError.invalid("Invalid fill hand stitch settings in \(object.name).")}
            }
            if let jagged=object.digitizing?.jaggedEdge {
                guard object.kind == .satin || object.kind == .fill,jagged.isValid else{throw DesignError.invalid("Invalid jagged edge settings in \(object.name).")}
            }
            if object.kind == .satin || object.kind == .fill {
                let s=object.settings
                guard object.allNodes.count<=2000,(object.holes?.count ?? 0)<=100 else {throw DesignError.invalid("‘\(object.name)’ has more than 2,000 points or 100 holes, the most one shape can have.")}
                guard (0.15...10).contains(s.spacing),(0...2).contains(s.expansion),(-180...180).contains(s.angle),
                      DigitizingSettings.maximumSatinRange.contains(s.maximumSatin),s.satinSplit.map(DigitizingSettings.satinSplitRange.contains) ?? true,(0...3).contains(s.inset),(0.5...5).contains(s.underlaySpacing),
                      object.kind == .fill ? (UnderlayStyle.fillTypes+[.edgeAndSparse]).contains(s.underlay) : [.none,.center,.edge,.zigzag,.doubleZigzag,.auto].contains(s.underlay),
                      s.secondUnderlay.map({s.underlay != .none && s.underlay != .auto && s.underlay != .edgeAndSparse && ($0 != s.underlay || s.crossesTatami) && (object.kind == .fill ? UnderlayStyle.fillTypes.filter{$0 != .none} : [.center,.edge,.zigzag,.doubleZigzag]).contains($0)}) ?? true,
                      s.secondInset.map((0...3).contains) ?? true,s.secondSpacing.map((0.5...5).contains) ?? true,
                      [s.underlayLength,s.secondLength].allSatisfy({$0.map(DigitizingSettings.underlayLengthRange.contains) ?? true}),
                      [s.underlayAngle,s.secondAngle].allSatisfy({$0.map((-180...180).contains) ?? true}),
                      s.pullPercent.map({object.kind == .satin && DigitizingSettings.pullPercentRange.contains($0)}) ?? true,
                      s.pushCompensation.map({object.kind == .fill && DigitizingSettings.pushCompensationRange.contains($0)}) ?? true else {throw DesignError.invalid("Invalid digitizing settings in \(object.name).")}
                // The fill style's own settings: out-of-range values would make the fill engines overflow or run for ages.
                guard s.radialCenter.map({ $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 }) ?? true,
                      s.angleLineCenter.map({ $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 }) ?? true,
                      s.angleLineLength.map({ $0.isFinite && $0 > 0 && $0 <= 30_000 }) ?? true,
                      s.angleLines.map({ lines in lines.count <= 100 && lines.allSatisfy { $0.count == 2 && $0.allSatisfy { $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 } } }) ?? true,
                      s.guideLine.map({ line in line.count <= 20_000 && line.allSatisfy { $0.finite && abs($0.x) <= 10_000 && abs($0.y) <= 10_000 } }) ?? true,
                      s.waveHeight.map(DigitizingSettings.waveHeightRange.contains) ?? true,
                      s.waveLength.map(DigitizingSettings.waveLengthRange.contains) ?? true else {throw DesignError.invalid("Invalid fill style settings in \(object.name).")}
            }
        }
        if let fabricColor { guard (0...0xffffff).contains(fabricColor) else { throw DesignError.invalid("Invalid fabric color.") } }
        if let artwork {
            guard artwork.center.finite, artwork.width.isFinite, artwork.height.isFinite,
                  (0.1...10_000).contains(artwork.width), (0.1...10_000).contains(artwork.height),
                  (0...1).contains(artwork.opacity), artwork.data.count <= 50_000_000 else { throw DesignError.invalid("Invalid reference artwork.") }
        }
        if let plan = cachedPlan {
            guard plan.commands.count <= 1_000_000, plan.threads.count <= 10_000,
                  plan.commands.allSatisfy({ $0.point.finite && abs($0.point.x) <= 10_000 && abs($0.point.y) <= 10_000 && ($0.op == .end || plan.threads.indices.contains($0.thread)) }) else { throw DesignError.invalid("Invalid cached stitch preview.") }
        }
    }
}

public enum DesignError: LocalizedError {
    case invalid(String)
    public var errorDescription: String? { if case let .invalid(message) = self { return message }; return nil }
}

public enum StitchOperation: String, Codable, Hashable, Sendable { case stitch, jump, trim, colorChange, stop, end }
public struct StitchCommand: Codable, Equatable, Sendable {
    public var op: StitchOperation
    public var point: Point
    public var thread: Int
    public var objectID: UUID?
    public var underlay: Bool?
    public init(_ op: StitchOperation, _ point: Point, thread: Int, objectID: UUID? = nil) {
        self.op = op; self.point = point; self.thread = thread; self.objectID = objectID
    }
}
public struct StitchPlan: Codable, Equatable, Sendable {
    public var commands: [StitchCommand] = []
    public var threads: [ThreadColor] = []
    public var warnings: [String] = []
    public init() {}
    public var stitchCount: Int { commands.lazy.filter { $0.op == .stitch }.count }
    public var outsidePoints: [Point] { commands.filter { $0.op == .stitch || $0.op == .jump }.map(\.point) }
}

/// When an object cuts its thread after sewing: never, always, or only when the next object starts far enough away
/// (the design's trim distance) that a plain stitch across would show.
public enum TrimRule: String, CaseIterable, Sendable {
    case off, always, whenFar
    public var title: String {
        switch self { case .off: return "Off"; case .always: return "Always"; case .whenFar: return "When far" }
    }
}

extension RunObject {
    /// `trimAfter` and `trimAlways` as one three-way choice.
    public var trimRule: TrimRule {
        get { !trimAfter ? .off : trimAlways == true ? .always : .whenFar }
        set { trimAfter = newValue != .off; trimAlways = newValue == .always ? true : nil }
    }
}

extension DigitizingSettings {
    /// The fill styles whose Row spacing is measured across two rows.
    public static let pairedRowStyles:[FillStyle]=[.tatami,.wave,.guided]
    /// The gap between neighbouring rows or passes, in mm: half the spacing for fills of those styles (when it's
    /// measured across two rows), otherwise the spacing itself.
    public var rowGap:Double { kind == .fill && spacingAcrossTwoRows == true && Self.pairedRowStyles.contains(fillStyle ?? .tatami) ? spacing/2 : spacing }
    /// What Row spacing means for these settings, for its help text.
    public var rowSpacingHelp:String {
        rowGap < spacing ? "Measured across two rows, from a row to the next one sewn the same way: 0.40 mm lays rows 0.20 mm apart. Smaller is denser and uses more stitches."
                         : "Gap between each pass of thread. Smaller gaps give fuller coverage and use more stitches."
    }
}

extension Design {
    /// An object still called by the name it was given for its stitch and number ("Zigzag 2") takes its new stitch's
    /// name when the stitch changes ("Ripple 2"), so lists say what it sews. A name typed in (anything else) stays.
    public mutating func renameAfterStitches(from previous: Design) {
        let before = Dictionary(previous.objects.map { ($0.id, $0.stitchTitle) }, uniquingKeysWith: { first, _ in first })
        for i in objects.indices {
            guard let old = before[objects[i].id], old != objects[i].stitchTitle, objects[i].name.hasPrefix(old + " ") else { continue }
            let number = objects[i].name.dropFirst(old.count + 1)
            guard !number.isEmpty, number.allSatisfy(\.isNumber) else { continue }
            objects[i].name = "\(objects[i].stitchTitle) \(number)"
        }
    }
    /// Brings a design saved before Row spacing was measured across two rows up to date: those fills' spacing is
    /// doubled, so they sew exactly as before. Hand-edited stitches that matched their object still do.
    public mutating func measureSpacingAcrossTwoRows() {
        for i in objects.indices where objects[i].digitizing != nil && objects[i].digitizing!.spacingAcrossTwoRows != true {
            let edited = objects[i].hasCurrentStitchEdits
            if objects[i].kind == .fill && DigitizingSettings.pairedRowStyles.contains(objects[i].settings.fillStyle ?? .tatami) {
                objects[i].digitizing!.spacing = min(10, objects[i].digitizing!.spacing * 2)
            }
            objects[i].digitizing!.spacingAcrossTwoRows = true
            if edited { objects[i].refreshStitchEdits() }
        }
    }
    /// Brings a design saved before each underlay had its own settings up to date, so it sews exactly as before:
    /// a fill's Edge + sparse becomes Underlay 1, an edge run, and Underlay 2, tatami rows, and an Underlay 2 gets
    /// its own copy of the inset and spacing it shared with Underlay 1. Hand-edited stitches that matched their
    /// object still do.
    public mutating func splitEdgeAndSparse() {
        for i in objects.indices where objects[i].digitizing != nil {
            let s = objects[i].digitizing!
            guard s.underlay == .edgeAndSparse || (s.secondUnderlay != nil && (s.secondInset == nil || s.secondSpacing == nil)) else { continue }
            let edited = objects[i].hasCurrentStitchEdits
            if s.underlay == .edgeAndSparse {
                // Both parts sewed with the one inset and spacing, at the starting length and angle.
                objects[i].digitizing!.underlay = .edge; objects[i].digitizing!.secondUnderlay = .tatami
                objects[i].digitizing!.secondInset = s.inset; objects[i].digitizing!.secondSpacing = s.underlaySpacing
                objects[i].digitizing!.underlayAngle = nil; objects[i].digitizing!.secondLength = nil; objects[i].digitizing!.secondAngle = nil
            } else {
                // Choosing Underlay 2 copies Underlay 1's numbers into any it doesn't have; this does it for older ones.
                objects[i].digitizing!.secondInset = s.secondInset ?? s.inset
                objects[i].digitizing!.secondSpacing = s.secondSpacing ?? s.underlaySpacing
            }
            if edited { objects[i].refreshStitchEdits() }
        }
    }
}
