// NSDocument owns editable state, undo history, package storage and cancellable stitch generation.
import AppKit
import Combine
import EmbroideryCore

/// Where the pointer is over the canvas, in mm (nil when it's elsewhere). It's separate from EditorState so the
/// many pointer moves only redraw the status bar's readout, not every panel.
@MainActor final class PointerReadout: ObservableObject { @Published var position: Point? }

enum Tool: String, Codable { case select, run, satin, fill, hole, node, pan, entryExit, artwork,   // artwork: move and size the reference image
    openShape, closedShape, rectangle, ellipse, basicShape,
    freehandOpen, freehandClosed,   // Freehand shapes: press and drag, the line follows the pointer, letting go finishes
    knife,     // click points across shapes, then Return cuts them along that line
    stitchEdit,   // Edit Stitch: select, move, delete and add one object's needle points
    addAngles, removeAngles,   // add stitch angle lines to a fill (two clicks each), or click one to remove it
    branch,    // Branching: click where the branch starts, then where it ends (Return lets OpenHoop choose)
    wreath,    // Wreath: click the center, then set the copies in Properties and apply
    scatter,   // Scatter: set the copies in Properties, Shuffle until it looks right, and apply
    paintStitches,   // Paint stitches: auto-digitize's patches over the picture; click them with a brush to set each one's stitch
    zoomBox,   // drag a box to zoom into it, then go back to the tool before
    measure,   // drag to measure a distance and angle
    hooping,   // Hoopings: drag the hoopings of a multi-hooped design, click one to see what it sews
    text       // Add Lettering: click where the new lettering goes
    /// The tools that place points one click at a time.
    var draws:Bool {[.run,.satin,.fill,.hole,.openShape,.closedShape,.knife].contains(self)}
    /// The tools that make new objects in the current thread. While one is on, picking a thread is for the next shape,
    /// not the one just made (which stays selected): Esc goes back to Select to recolor that.
    var makesObjects:Bool {[.run,.satin,.fill,.openShape,.closedShape,.rectangle,.ellipse,.basicShape,.freehandOpen,.freehandClosed].contains(self)}
    /// The tools that drag out a whole shape at once.
    var dragsShape:Bool {[.rectangle,.ellipse,.basicShape].contains(self)}
    /// True when the outline being drawn closes back on itself.
    var drawsClosed:Bool {[.fill,.hole,.closedShape,.freehandClosed,.rectangle,.ellipse,.basicShape].contains(self)}
    /// The tools that draw a stroke following the pointer.
    var freehand:Bool {[.freehandOpen,.freehandClosed].contains(self)}
    /// The tools whose new object takes the Next shape bar's choices: one stitch for an open shape, a fill and an
    /// outline for a closed one.
    var isShapeTool:Bool {[.openShape,.closedShape,.freehandOpen,.freehandClosed].contains(self)}
    var makesOpenShape:Bool {self == .openShape || self == .freehandOpen}
    /// The shape a drag draws: the Rectangle and Ellipse tools' own, or the one picked for Basic Shapes. nil for
    /// tools that don't drag out shapes.
    @MainActor var draggedShape:BasicShape? {
        switch self {case .rectangle:return .rectangle;case .ellipse:return .ellipse;case .basicShape:return Preferences.shared.shapes.basicShape;default:return nil}
    }
    /// The tool each tool command turns on.
    static let forCommand:[CommandID:Tool]=[.selectTool:.select,.runTool:.run,.satinTool:.satin,.fillTool:.fill,.holeTool:.hole,.nodeTool:.node,.panTool:.pan,
        .entryExitTool:.entryExit,.artworkTool:.artwork,.openShapeTool:.openShape,.closedShapeTool:.closedShape,.freehandOpenTool:.freehandOpen,.freehandClosedTool:.freehandClosed,.rectangleTool:.rectangle,.ellipseTool:.ellipse,.basicShapeTool:.basicShape,.zoomBoxTool:.zoomBox,.measureTool:.measure,.hoopingsTool:.hooping,.knifeTool:.knife,.branching:.branch,.wreath:.wreath,.scatter:.scatter,.addStitchAngles:.addAngles,.removeStitchAngles:.removeAngles,.editStitches:.stitchEdit,.lettering:.text]
}
struct NodeLocation:Equatable {var object:UUID;var ring:Int;var index:Int}
/// One needle point of an object's stitches, for Edit Stitch: which section (run of stitches) and which point in it.
struct StitchRef:Hashable {var section:Int;var index:Int}

@MainActor final class EditorState: ObservableObject {
    weak var document: DesignDocument?
    weak var canvas: DesignCanvas?
    // The summary reads names and the fabric from the design too, so a design change clears it even when the
    // stitches can't be worked out (or aren't ready yet).
    @Published var design = Design() { didSet { planFacts = nil; hoopingFacts = nil; stepFacts = nil } }
    // A choice just made in a picture menu stays previewed until these fresh stitches arrive.
    @Published var plan = StitchPlan() { didSet { planFacts = nil; hoopingFacts = nil; stepFacts = nil; timelineFacts = nil; if settingsPreview?.kept == true { settingsPreview = nil } } }
    /// While pointing at a choice in a picture menu (Fill style, Pattern): the selected objects' stitches with it (PictureMenu.swift).
    @Published var settingsPreview: SettingsPreview?
    var settingsPreviewTask: Task<StitchPlan, Error>?
    let pointer = PointerReadout()
    /// Numbers read from the current plan, worked out once per plan (a plan can have a million commands).
    private var planFacts: (summary: ProductionSummary, counts: [UUID: Int])?
    private var facts: (summary: ProductionSummary, counts: [UUID: Int]) {
        if let planFacts { return planFacts }
        let facts = (ProductionSummary(plan: plan, design: design), plan.stitchCountsByObject)
        planFacts = facts; return facts
    }
    /// The plan's stitch, thread, trim and stop counts, size and thread steps (as on the production worksheet).
    var summary: ProductionSummary { facts.summary }
    /// How many stitches each object sews.
    var stitchCounts: [UUID: Int] { facts.counts }
    /// Which hooping sews each object (MultiHooping.swift), worked out once per design and plan; nil when the design
    /// is sewn in one hooping.
    var hoopingAssignment: HoopingAssignment? {
        guard design.multiHooping != nil else { return nil }
        if let hoopingFacts { return hoopingFacts }
        hoopingFacts = design.hoopingAssignment(plan: plan); return hoopingFacts
    }
    private var hoopingFacts: HoopingAssignment?
    /// The hooping picked in the Hoopings list (an index into the design's hoopings): the canvas fades what the
    /// others sew. nil when none is picked.
    @Published var selectedHooping: Int?
    @Published var selection: Set<UUID> = [] {
        didSet {
            // Keep the click order: drop what left the selection, then add what joined it. Objects that joined
            // together (a group, Select All) go in their sewing order.
            let joined = selection.subtracting(oldValue)
            selectionOrder.removeAll { !selection.contains($0) }
            if !joined.isEmpty { selectionOrder += design.objects.map(\.id).filter(joined.contains) }
            if let angle = selectedAngle, !selection.contains(angle.object) { selectedAngle = nil }
            if selection != oldValue { toolPicked = false; skewHandles = false }   // the selection's properties and resize handles show again
        }
    }
    /// True once the selection is clicked again with Select: the handles on its sides then lean it (skew) instead of
    /// stretching it. Any change to the selection brings the stretch handles back.
    var skewHandles = false
    /// The same for the reference image with Move & Size Artwork: clicking the image turns the handles on its sides
    /// into skew handles. Picking another tool brings the corner handles alone back.
    var artworkSkewHandles = false
    /// True after Crop in the Reference image panel: dragging a box over the image (with Move & Size Artwork) keeps
    /// just that part. Letting go, Esc, or another tool ends it.
    @Published var croppingArtwork = false
    /// True just after a tool with Next shape choices is picked: Properties shows those choices even while something
    /// is selected, until the selection changes (such as the shape just drawn being selected).
    @Published var toolPicked = false
    /// The selected objects in the order they were selected (for Sequence by Selection Order and aligning).
    private(set) var selectionOrder: [UUID] = []
    @Published var tool: Tool = .select {
        // Angle lines only show with Edit Nodes or the angle tools; on any other, none can stay chosen (or Delete
        // would remove a line you can't see).
        didSet {
            if ![.node, .addAngles, .removeAngles].contains(tool) { selectedAngle = nil }; canvas?.toolDidChange()
            if tool != oldValue { artworkSkewHandles = false; croppingArtwork = false }
            // Reviewing carries on with the tools that look and set start and end points; drawing tools finish it.
            if reviewing && ![.select, .entryExit, .node, .pan, .zoomBox].contains(tool) { reviewing = false }
            // Leaving Paint Stitches (Esc, another tool) drops the painting; zooming keeps it.
            if oldValue == .paintStitches && ![.paintStitches, .zoomBox, .pan].contains(tool) { stitchPaint = nil; paintChoices = [:]; paintBuilding = false }
            // A tool with choices in Properties (the next shape's, a point's type) opens the panel if it's closed.
            if tool != oldValue, ToolOptions.applies(to: tool), !Preferences.shared.panels.isVisible(.properties) {
                Preferences.shared.updatePanels { $0.show(.properties) }
            }
        }
    }
    /// While the Zoom Box tool is on: the tool to go back to once the box is drawn.
    var toolBeforeZoom: Tool = .select
    @Published var selectedNode:NodeLocation?
    @Published var holeTarget:UUID?
    /// With Add or Remove Stitch Angles: the fill whose angle lines are being changed, and the first point of the
    /// line being added.
    var angleTarget:UUID?
    @Published var angleStart:Point?
    /// The stitch angle line clicked (a fill and which of its lines), which Delete removes; nil when none is.
    @Published var selectedAngle:(object:UUID,index:Int)?
    /// Which underlay stitches the canvas shows: all of them, none, or only underlay (for every object, or for the
    /// selected ones). Only shown or hidden is remembered between launches, so the app never opens showing just
    /// underlay.
    @Published var underlayView: UnderlayView = (Preferences.shared.shown.underlay ?? true) ? .shown : .hidden {
        didSet { if underlayView == .shown || underlayView == .hidden { Preferences.shared.updateShown { $0.underlay = underlayView == .shown } } }
    }
    /// True unless underlay is hidden: the Show Underlay button and menu item look on.
    var showUnderlay: Bool { underlayView != .hidden }
    /// The density map: heavy (yellow) and too dense (red) 1 mm squares drawn over the stitches.
    @Published var showDensity = Preferences.shared.shown.density ?? false { didSet { Preferences.shared.updateShown { $0.density = showDensity } } }
    @Published var draft: [PathNode] = [] {
        didSet { if draft != oldValue { document?.draftDidChange() }; if draft.isEmpty { continuing = nil; drawingInto = nil } }
    }
    /// While continuing a finished line or satin (continueDrawing): the object, and true when it was picked up at its
    /// start (the draft then runs backwards). nil while drawing a new object.
    var continuing: (id: UUID, fromStart: Bool)?
    /// While drawing more points into a closed outline (drawInto): the object, and how many points the draft starts
    /// with that come after the picked one, which finishing moves back to the end. nil otherwise.
    var drawingInto: (id: UUID, leading: Int)?
    @Published var currentColor = ThreadColor.palette[0]
    /// Set when the lettering's text box in Properties should take the keyboard; the box clears it once it has.
    @Published var letteringTextFocusRequested = false
    /// Set when the monogram's Initials box in Properties should take the keyboard; the box clears it once it has.
    @Published var monogramInitialsFocusRequested = false
    // What the canvas shows (the grid and the Show list). They're view choices, so they aren't saved in the design
    // or undone; each one switched is remembered in Preferences, and new and opened designs start with it.
    @Published var grid = Preferences.shared.shown.grid ?? true { didSet { Preferences.shared.updateShown { $0.grid = grid } } }
    @Published var snap = false
    @Published var needles = Preferences.shared.shown.needles ?? true { didSet { Preferences.shared.updateShown { $0.needles = needles } } }
    @Published var showStitches = Preferences.shared.shown.stitches ?? true { didSet { Preferences.shared.updateShown { $0.stitches = showStitches } } }
    /// Every object's outline, not just the selection's.
    @Published var showOutlines = Preferences.shared.shown.outlines ?? false { didSet { Preferences.shared.updateShown { $0.outlines = showOutlines } } }
    /// Travel moves between parts: nil until switched with ⇧C, and until then shown in the stitch view and hidden
    /// in Thread View. Once switched, the choice holds in both views.
    @Published var connectors: Bool? = Preferences.shared.shown.connectors { didSet { Preferences.shared.updateShown { $0.connectors = connectors } } }
    @Published var hideOthers = false   // show only the selection
    var showsConnectors: Bool { connectors ?? !Preferences.shared.threadView }
    /// True if the canvas shows the object: it isn't hidden, and if Hide Unselected is on, it's selected (with
    /// nothing selected, everything shows).
    func isShown(_ object: RunObject) -> Bool { object.visible && (!hideOthers || selection.isEmpty || selection.contains(object.id)) }
    @Published var busy = false
    @Published var exporting = false
    @Published var generationError: String?
    /// The objects that can't be sewn while there's a stitch error: outlined in red, while the rest show fresh stitches.
    @Published var brokenObjects: Set<UUID> = []
    @Published var zoom = 5.0
    @Published var playback = 1.0
    @Published var playing = false
    @Published var status = "Choose Running Stitch (\(Preferences.shared.key(.runTool))) to begin tracing."
    var revision = 0
    var compiledRevision = -1
    var selected: RunObject? { design.objects.first { selection.contains($0.id) } }
    var hasVersionMismatch: Bool { design.engineVersion != Design.engineVersion }
    func focusCanvas() { canvas?.window?.makeFirstResponder(canvas) }
    // MARK: Artwork opacity slider
    /// The artwork's opacity while its slider is dragged: the canvas shows it live, and letting go saves it as one
    /// step you can undo (rather than one for every little movement of the slider).
    @Published var artworkOpacityPreview: Double?
    /// View › Show › Reference Image on Top: draws the picture over every object, wherever its row sits in the sewing
    /// order. Only this window's view; the design doesn't change.
    @Published var artworkOnTop = false
    private var draggingArtworkOpacity = false
    /// A new value from the slider. Outside a drag (such as from the keyboard) it's saved straight away.
    func previewArtworkOpacity(_ value: Double) {
        artworkOpacityPreview = value
        if !draggingArtworkOpacity { saveArtworkOpacity() }
    }
    /// The slider's drag starting (true) or ending (false); the end saves the last value.
    func artworkOpacitySlider(editing: Bool) {
        draggingArtworkOpacity = editing
        if !editing { saveArtworkOpacity() }
    }
    private func saveArtworkOpacity() {
        guard let value = artworkOpacityPreview else { return }
        artworkOpacityPreview = nil
        if value != design.artwork?.opacity { edit("Artwork Opacity") { $0.artwork?.opacity = value } }
    }
    /// Changes the design as one step you can undo. Returns false (and says why) in an older project, which must be
    /// regenerated before it can be edited, or when the change would make a design that can't be saved, so callers
    /// don't report a change that didn't happen.
    /// Edits sharing a `run` name in a row (such as fonts tried one after another on one lettering) undo as one step.
    @discardableResult func edit(_ name: String, run: String? = nil, _ block: (inout Design) -> Void) -> Bool {
        guard !hasVersionMismatch else { status = "Regenerate this older project before editing."; return false }
        var next = design; block(&next)
        guard document?.replace(next, action: name, run: run) ?? true else { return false }
        if !playing { playback = 1 }   // after an edit, show the whole design rather than a paused part of it
        return true
    }
    func editSelected(_ name: String, _ block: (inout RunObject) -> Void) {
        edit(name) { next in for index in next.objects.indices where selection.contains(next.objects[index].id) && !next.objects[index].locked { block(&next.objects[index]) } }
    }
    // MARK: Review Sewing Order (SewingReview.swift, ReviewSection.swift)
    /// True while reviewing the sewing order: the canvas shows the design sewn up to the selected step and how the
    /// needle got there, and Properties shows the step at its top.
    @Published var reviewing = false
    /// The Properties tab last picked (PropertiesTabs.swift): it stays picked as other objects are selected.
    @Published var propertiesTab = PropertiesTab.stitch
    /// While reviewing: true shows the whole route at once (each step's number at its start, and the moves between
    /// steps) instead of one step at a time.
    @Published var reviewShowsRoute = false
    /// The design's sewing steps, worked out once per design and plan.
    var sewingSteps: [SewingStep] {
        if let stepFacts { return stepFacts }
        let steps = design.sewingSteps(plan: plan); stepFacts = steps; return steps
    }
    private var stepFacts: [SewingStep]?
    /// The stitch player's timeline (colors, objects, trims and stops), worked out once per plan rather than on every
    /// frame of playback.
    var playerTimeline: PlayerTimeline {
        if let timelineFacts { return timelineFacts }
        let timeline = plan.timeline; timelineFacts = timeline; return timeline
    }
    private var timelineFacts: PlayerTimeline?
    /// While reviewing, the step being looked at: the first one that sews something selected (nil with nothing selected).
    var reviewStep: (index: Int, step: SewingStep)? {
        guard reviewing, !selection.isEmpty, let index = sewingSteps.firstIndex(where: { $0.objects.contains(where: selection.contains) }) else { return nil }
        return (index, sewingSteps[index])
    }
    /// Moves the review on (`by` 1) or back (-1) a step by selecting what it sews, and shows that step (not the
    /// route). With nothing selected, on goes to the first step and back to the last.
    func stepReview(by delta: Int) {
        let steps = sewingSteps
        guard !steps.isEmpty else { status = "Nothing to review yet: the design has no stitches."; return }
        showStep(reviewStep.map { min(max($0.index + delta, 0), steps.count - 1) } ?? (delta > 0 ? 0 : steps.count - 1))
    }
    /// Shows step `index` (as one step, not the route) by selecting what it sews.
    func showStep(_ index: Int) {
        let steps = sewingSteps
        guard steps.indices.contains(index) else { return }
        selection = Set(steps[index].objects)
        reviewShowsRoute = false
        status = "Step \(index + 1) of \(steps.count): \(stepName(steps[index]))."
    }
    /// The moves worth a second look (SewingReview.swift), by step index.
    var sewingWarnings: [Int: SewingWarning] { design.sewingWarnings(sewingSteps) }
    /// The objects sewn by steps with a warning, which Sewing order marks while reviewing.
    var warnedObjects: Set<UUID> {
        let steps = sewingSteps
        return Set(sewingWarnings.keys.flatMap { steps[$0].objects })
    }
    /// A step's name: the object's, or the text of a piece of lettering.
    func stepName(_ step: SewingStep) -> String {
        guard let object = design.objects.first(where: { $0.id == step.objects.first }) else { return "Step" }
        return object.lettering.map { "“\($0.lines.joined(separator: " / "))”" } ?? object.name
    }
    // MARK: Stop at Jumps (JumpStops.swift)
    /// The objects Stop at Jumps works on: the selection, or the whole design when nothing is selected.
    var jumpStopScope: Set<UUID>? { selection.isEmpty ? nil : selection }
    /// Takes off the stops Stop at Jumps added (in the selection, or the whole design) if there are any; otherwise
    /// adds Stop after to each object there that ends in a jump. Either way it's one step you can undo.
    func toggleJumpStops() {
        let scope = jumpStopScope
        var next = design
        if design.hasJumpStops(in: scope) {
            let removed = next.removeJumpStops(in: scope)
            if edit("Remove Jump Stops", { $0 = next }) { status = "Removed \(removed) stop\(removed == 1 ? "" : "s") at jumps." }
            return
        }
        // Which objects jump is read from the stitches, so they must be up to date.
        guard !busy, compiledRevision == revision, generationError == nil else { status = "Wait for the current stitches first."; return }
        let added = next.addJumpStops(using: plan, in: scope)
        guard added > 0 else { status = "No jumps to stop at: each object here carries straight on or changes thread."; return }
        guard edit("Stop at Jumps", { $0 = next }) else { return }
        // PES and most machine files hold at most 255 thread steps, and each stop is one.
        let steps = summary.steps.count + added
        status = "Added \(added) stop\(added == 1 ? "" : "s"): the machine pauses after each jump so you can snip it."
            + (steps > 255 ? " That's \(steps) steps, more than the 255 a machine file holds." : "")
    }
    // MARK: Thread palette (ThreadPalette.swift, PaletteRow.swift)
    /// Makes `color` the current thread, recolors the selection and keeps the thread in the design's palette, all as
    /// one Undo step. While a drawing tool is on, the thread is only for the next shapes: the one just drawn (still
    /// selected) keeps its own.
    func chooseThread(_ color: ThreadColor) {
        currentColor = color
        let forNextShape = tool.makesObjects
        edit("Thread Color") { next in
            if !forNextShape {
                for index in next.objects.indices where selection.contains(next.objects[index].id) && !next.objects[index].locked { next.objects[index].color = color }
            }
            next.addToPalette(color)
        }
        if forNextShape { status = "Next shapes sew in \(color.name)." + (selection.isEmpty ? "" : " To recolor the selected shape, press Esc first.") }
    }
    func addCurrentThreadToPalette() { edit("Add Thread to Palette") { [currentColor] in $0.addToPalette(currentColor) } }
    /// Takes `color` out of the palette (nothing happens while an object sews in it).
    func removeFromPalette(_ color: ThreadColor) { edit("Remove Thread from Palette") { $0.removeFromPalette(color) } }
    func removeUnusedThreads() { edit("Remove Unused Threads") { $0.removeUnusedFromPalette() } }
    /// Gives one object a name of your own, as one Undo step. Spaces around it are trimmed; an empty or unchanged
    /// name changes nothing.
    func rename(_ id: UUID, to name: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, let object = design.objects.first(where: { $0.id == id }), object.name != name else { return }
        edit("Rename Object") { next in if let index = next.objects.firstIndex(where: { $0.id == id }) { next.objects[index].name = name } }
    }
    /// Sets the width of the selected even-width satins (satin borders and satins made from a line), rebuilding each
    /// around its middle line, as one Undo step. If one can't sew that wide, nothing changes and the status line says why.
    func setSatinWidth(_ width: Double) {
        var rebuilt: [UUID: RunObject] = [:]
        do {
            for object in design.objects where selection.contains(object.id) && !object.locked && SatinLine.evenWidth(of: object) != nil {
                rebuilt[object.id] = try SatinLine.rewidth(object, to: width)
            }
        } catch { status = error.localizedDescription; return }
        guard !rebuilt.isEmpty else { return }
        edit("Satin Width") { next in for index in next.objects.indices { if let new = rebuilt[next.objects[index].id] { next.objects[index] = new } } }
    }
    /// Turns smart corners on or off for the selected even-width satins, rebuilding each around its middle line at
    /// its own width, as one Undo step. If one can't sew that way, nothing changes and the status line says why.
    func setSmartCorners(_ on: Bool) {
        var rebuilt: [UUID: RunObject] = [:]
        do {
            for object in design.objects where selection.contains(object.id) && !object.locked {
                guard let width = SatinLine.evenWidth(of: object) else { continue }
                rebuilt[object.id] = try SatinLine.rebuilt(object, width: width, smartCorners: on)
            }
        } catch { status = error.localizedDescription; return }
        guard !rebuilt.isEmpty else { return }
        edit(on ? "Smart Corners" : "Round Corners") { next in for index in next.objects.indices { if let new = rebuilt[next.objects[index].id] { next.objects[index] = new } } }
    }
    /// The selected point (Edit Nodes), if it still exists.
    var selectedPathNode: PathNode? {
        guard let location = selectedNode, let object = design.objects.first(where: { $0.id == location.object }) else { return nil }
        let nodes = location.ring < 0 ? object.nodes : (object.holes ?? []).indices.contains(location.ring) ? object.holes![location.ring] : []
        return nodes.indices.contains(location.index) ? nodes[location.index] : nil
    }
    /// Makes the selected point a smooth (curve) point or a sharp corner, as one undoable step. A corner loses its
    /// handles; a new smooth point starts with automatic ones that follow its neighbours.
    func setSelectedNode(smooth: Bool) {
        guard let location = selectedNode, let node = selectedPathNode,
              design.objects.first(where: { $0.id == location.object })?.locked == false else {
            status = "Choose \(Preferences.shared.key(.nodeTool)) and click a point first, then switch it between corner and smooth."; return
        }
        guard node.smooth != smooth else { return }
        edit(smooth ? "Make Smooth Point" : "Make Corner Point") { design in
            guard let i = design.objects.firstIndex(where: { $0.id == location.object }) else { return }
            if location.ring < 0 { design.objects[i].nodes[location.index].toggleSmooth() } else { design.objects[i].holes?[location.ring][location.index].toggleSmooth() }
        }
        status = smooth ? "Smooth point: the outline curves through it. Drag its handles to shape the curve." : "Corner point: the outline turns sharply here."
    }
    /// Adds a point to the path being drawn (`smooth`: a curve point, else a corner). A click on the point just placed
    /// (within `reach` mm) changes that point's type instead of adding a second point on the same spot, which would
    /// only make a tiny loop: right-click makes it a curve point, left-click a corner.
    func addDraftPoint(_ point: Point, smooth: Bool, reach: Double) {
        if let last = draft.last, last.point.distance(to: point) <= reach {
            draft[draft.count - 1].smooth = smooth
            status = smooth ? "That point is now a curve point." : "That point is now a corner."
            return
        }
        draft.append(PathNode(point, smooth: smooth))
    }
    func finishPath() {
        guard !hasVersionMismatch else{return}
        if let shape=tool.draggedShape {
            // Return while the mouse is still dragging out the shape does nothing (letting go adds it). A shape
            // following the pointer after a click, or left unfinished (as when a draft is restored after a crash),
            // is added as it is.
            if canvas?.isDraggingShape != true {canvas?.cancelShapeDrag();finishShape(shape)}
            return
        }
        if tool == .knife {cutAlongDraft();return}
        let minimum=tool == .satin ? 4 : [.fill,.hole,.closedShape,.freehandClosed].contains(tool) ? 3:2
        guard draft.count>=minimum else{status="Place at least \(minimum) points to finish.";return}
        if tool == .satin && draft.count%2 != 0{status="Complete the right edge of this satin pair before finishing.";return}
        if let continuing {finishContinuing(continuing.id,fromStart:continuing.fromStart);return}
        if let drawingInto {finishDrawingInto(drawingInto.id,leading:drawingInto.leading);return}
        if tool == .hole {
            guard let id=holeTarget,let target=design.objects.first(where:{$0.id==id && $0.kind == .fill && !$0.locked}) else{status="Select an unlocked fill before adding a hole.";return}
            var candidate=target;candidate.holes=(candidate.holes ?? [])+[draft]
            do{try AreaGeometry.validate(([candidate.nodes]+(candidate.holes ?? [])).map{AreaGeometry.ring($0)})}catch{status=error.localizedDescription;return}
            edit("Add Fill Hole"){d in if let i=d.objects.firstIndex(where:{$0.id==id}){d.objects[i]=candidate}}
            draft=[];selection=[id];tool = .select;holeTarget=nil;status="Hole added. Its boundary can be edited with N.";return
        }
        if tool.isShapeTool {
            // The stitch picked for Open or Closed Shape goes on the new object (a closed shape can get a fill and an
            // outline: two objects); it's named after that stitch.
            let shapes=Preferences.shared.shapes,name="Shape \(design.objects.count+1)"
            var made:[RunObject]
            do {
                if tool.makesOpenShape {made=[try ShapeStitching.openShape(draft,stitch:shapes.openStitch,satinWidth:satinLineWidth,name:name,color:currentColor)]}
                else {made=try ShapeStitching.closedShape(draft,fill:shapes.closedFill,outline:shapes.closedOutline,satinWidth:satinLineWidth,name:name,color:currentColor)}
            } catch{status=error.localizedDescription;return}
            let title="\(made[0].stitchTitle) \(design.objects.count+1)"
            for index in made.indices {made[index].name=index==0 ? title:"\(title) outline"}
            addDrawn(made,action:(tool.freehand ? "Freehand" : "Digitize")+(tool.makesOpenShape ? " Open Shape" : " Closed Shape"));return
        }
        let kind:StitchKind=tool == .satin ? .satin : tool == .fill ? .fill:.run
        var object=RunObject(name:"\(kind.title) \(design.objects.count+1)",nodes:draft,color:currentColor)
        if kind != .run {object.digitizing=DigitizingSettings(kind:kind);object.closed=kind == .fill;object.stitchLength=kind == .fill ? 3:2.5}
        object=design.withFabric(Preferences.shared.withNewObjectDefaults(object))   // Settings' starting values, then the design's fabric values
        // A satin pair clicked right-then-left would twist the column so it's refused: swap it back (SatinPairs).
        let untangled=SatinPairs.untangle(object)
        if let untangled {object=untangled}
        edit("Draw \(kind.title)"){$0.objects.append(object)}
        draft=[];selection=[object.id];selectedNode=nil;stayInTool(after:"\(kind.title) added"+(untangled != nil ? " (a pair clicked right-then-left was swapped so the column sews)" : ""))
    }
    /// Continue drawing: a click on an end of a selected open line or satin with its tool. Its points become the
    /// drawing in progress, facing out of that end, so new clicks carry it on. Return puts them back in the object;
    /// Esc leaves it as it was.
    func continueDrawing(_ id:UUID,fromStart:Bool) {
        guard let object=design.objects.first(where:{$0.id==id}),object.canContinueDrawing else{return}
        draft=fromStart ? RunObject.reversedPath(object.nodes,satin:object.kind == .satin) : object.nodes
        continuing=(id,fromStart);selectedNode=nil
        status="Continuing ‘\(object.name)’ from its \(fromStart ? "start" : "end"): click to add \(object.kind == .satin ? "edge pairs" : "points"). Return finishes; Esc leaves it as it was."
    }
    /// Return while continuing: the points, old and new, go back into the object (turned back if it was picked up at
    /// its start), which keeps its name, thread, settings and place in the sewing order. One undoable step.
    private func finishContinuing(_ id:UUID,fromStart:Bool) {
        guard let index=design.objects.firstIndex(where:{$0.id==id}),design.objects[index].canContinueDrawing else{draft=[];status="That line can't be continued any more.";return}
        var candidate=design
        candidate.objects[index].nodes=fromStart ? RunObject.reversedPath(draft,satin:candidate.objects[index].kind == .satin) : draft
        let untangled=SatinPairs.untangle(candidate.objects[index])   // as when drawing a new satin
        if let untangled {candidate.objects[index]=untangled}
        do{try candidate.validate()}catch{status=error.localizedDescription;return}
        let name=candidate.objects[index].name
        edit("Continue Drawing"){$0=candidate}
        draft=[];selection=[id];selectedNode=nil;stayInTool(after:"‘\(name)’ continued"+(untangled != nil ? " (a pair clicked right-then-left was swapped so the column sews)" : ""))
    }
    /// Drawing into a closed outline: a click on a point of a selected fill or closed line with the Fill or Closed
    /// Shape tool. Its points become the drawing in progress, carrying on from that point, so new clicks go in between
    /// it and the next one. Return puts them back in the object; Esc leaves it as it was.
    func drawInto(_ id:UUID,after index:Int) {
        guard let object=design.objects.first(where:{$0.id==id}),object.canDrawInto,object.nodes.indices.contains(index) else{return}
        draft=object.drawing(continuingAfter:index)
        drawingInto=(id,object.nodes.count-1-index);selectedNode=nil
        status="Adding points to ‘\(object.name)’: click to add them after the point you picked. Return finishes; Esc leaves it as it was."
    }
    /// Return while drawing into a closed outline: the points, old and new, go back into the object in its own order
    /// (its first point stays first), keeping its name, thread, settings, holes and place in the sewing order. A fill
    /// whose new outline crosses itself or its holes is refused, and the drawing stays to fix. One undoable step.
    private func finishDrawingInto(_ id:UUID,leading:Int) {
        guard let index=design.objects.firstIndex(where:{$0.id==id}),design.objects[index].canDrawInto else{draft=[];status="That shape can't take more points any more.";return}
        var candidate=design
        candidate.objects[index].nodes=RunObject.outline(fromDrawing:draft,leading:leading)
        let object=candidate.objects[index]
        do {
            if object.kind == .fill {try AreaGeometry.validate(([object.nodes]+(object.holes ?? [])).map{AreaGeometry.ring($0)})}
            try candidate.validate()
        } catch{status=error.localizedDescription;return}
        edit("Add Points"){$0=candidate}
        draft=[];selection=[id];selectedNode=nil;stayInTool(after:"Points added to ‘\(object.name)’")
    }
    /// Add or Remove Stitch Angles: a click at `point`. Adding takes two clicks per line, across the fill, and adds
    /// it (one undoable step each); removing takes away the line within `reach` mm of the click.
    func clickForAngle(_ point: Point, reach: Double) {
        guard let id = angleTarget, let object = design.objects.first(where: { $0.id == id }) else { status = "Select one fill first."; return }
        let lines = object.settings.angleLines ?? []
        if tool == .removeAngles {
            guard let index = lines.indices.min(by: { gap(point, lines[$0]) < gap(point, lines[$1]) }), gap(point, lines[index]) <= reach else { status = "Click on one of the fill's stitch angle lines to remove it."; return }
            removeAngleLine(id, index)
            return
        }
        guard let start = angleStart else { angleStart = point; status = "Now click on the other side of the fill · Esc when done"; return }
        angleStart = nil
        guard start.distance(to: point) > 0.5 else { status = "Click two points further apart, across the fill."; return }
        var candidate = object; candidate.digitizing?.angleLines = lines + [[start, point]]
        if let problem = candidate.angleLineProblem { status = problem; return }
        guard edit("Add Stitch Angle", { design in if let i = design.objects.firstIndex(where: { $0.id == id }) { design.objects[i].digitizing?.angleLines = lines + [[start, point]] } }) else { return }
        status = "Stitch angle added: it reaches right across the fill, and between two lines the rows fan from one angle to the other. Click two more points for another, or press Esc when done."
    }
    // MARK: Edit Stitch
    /// The object whose stitches Edit Stitch is changing, and the needle points selected in it.
    var stitchEditTarget: UUID?
    @Published var selectedStitches: Set<StitchRef> = []
    private var sectionsCache: (key: String, sections: [StitchEdits.Section])?
    /// The target's stitches as Edit Stitch shows them: its edited stitches, or fresh ones worked out from it.
    var stitchSections: [StitchEdits.Section] {
        guard let id = stitchEditTarget, let index = design.objects.firstIndex(where: { $0.id == id }) else { return [] }
        let object = design.objects[index]
        let key = object.stitchSignature + "|" + String(object.stitchEdits?.hashValue ?? 0)
        if let cache = sectionsCache, cache.key == key { return cache.sections }
        let sections: [StitchEdits.Section]
        if let edits = object.stitchEdits, object.hasCurrentStitchEdits { sections = edits.sections }
        else { sections = ((try? StitchEngine.fresh(object, under: Array(design.objects[(index + 1)...])))?.sections ?? []).map { StitchEdits.Section(points: $0.points, underlay: $0.underlay, joined: $0.joined) } }
        sectionsCache = (key, sections); return sections
    }
    /// Starts Edit Stitch on the one selected object.
    func startStitchEdit() {
        guard selection.count == 1, let object = selected, [.run, .satin, .fill].contains(object.kind), !object.locked else { status = "Select one unlocked running line, satin or fill to edit its stitches."; return }
        stitchEditTarget = object.id; selectedStitches = []; tool = .stitchEdit
        status = "Edit Stitch · Click needle points to select (Shift adds) or drag a box · Drag to move · \(Preferences.shared.key(.delete)) deletes · Option-click a stitch to add a point · Esc when done"
    }
    /// Saves new stitches for the target as one undoable edit; they sew until its shape or settings change.
    func setStitches(_ sections: [StitchEdits.Section], action: String) {
        guard let id = stitchEditTarget else { return }
        let kept = sections.filter { $0.points.count >= 2 }
        edit(action) { design in
            if let i = design.objects.firstIndex(where: { $0.id == id }) { design.objects[i].stitchEdits = StitchEdits(sections: kept, signature: design.objects[i].stitchSignature) }
        }
    }
    /// Deletes the selected needle points; a run of stitches left with fewer than two points goes too.
    func deleteSelectedStitches() {
        guard !selectedStitches.isEmpty else { status = "Click needle points to select them first."; return }
        let removed = selectedStitches.count
        var sections = stitchSections
        for s in sections.indices { sections[s].points = sections[s].points.enumerated().filter { !selectedStitches.contains(StitchRef(section: s, index: $0.offset)) }.map(\.element) }
        selectedStitches = []
        setStitches(sections, action: "Delete Stitches")
        status = "Deleted \(removed) needle point\(removed == 1 ? "" : "s"). The edited stitches sew until the shape or a setting changes."
    }
    /// Adds a needle point at `point` on the stitch within `reach` mm of it, and selects it.
    func insertStitch(at point: Point, reach: Double) {
        var sections = stitchSections, best: (section: Int, index: Int, distance: Double)?
        for (s, section) in sections.enumerated() {
            for i in section.points.indices.dropLast() {
                let d = point.distance(to: AreaGeometry.projection(point, section.points[i], section.points[i + 1]))
                if d <= reach, best == nil || d < best!.distance { best = (s, i + 1, d) }
            }
        }
        guard let best else { status = "Option-click on a stitch to add a needle point there."; return }
        sections[best.section].points.insert(AreaGeometry.projection(point, sections[best.section].points[best.index - 1], sections[best.section].points[best.index]), at: best.index)
        setStitches(sections, action: "Add Stitch")
        selectedStitches = [StitchRef(section: best.section, index: best.index)]
        status = "Needle point added. Drag it to place it."
    }
    /// Removes one of a fill's stitch angle lines, as one undoable step.
    func removeAngleLine(_ id: UUID, _ index: Int) {
        guard let object = design.objects.first(where: { $0.id == id }), let count = object.settings.angleLines?.count, index < count else { return }
        guard !object.locked else { status = "Unlock the fill to change its stitch angles."; return }
        guard edit("Remove Stitch Angle", { design in if let i = design.objects.firstIndex(where: { $0.id == id }) { design.objects[i].digitizing?.angleLines?.remove(at: index); if design.objects[i].digitizing?.angleLines?.isEmpty == true { design.objects[i].digitizing?.angleLines = nil } } }) else { return }
        selectedAngle = nil
        status = count == 1 ? "Stitch angle removed. The fill's rows are straight again." : "Stitch angle removed."
    }
    /// The selected fill's stitch angle line within `reach` mm of `point`, if any, for clicking to select it.
    func angleLine(near point: Point, reach: Double) -> (object: UUID, index: Int)? {
        for object in design.objects where selection.contains(object.id) && !object.locked {
            let lines = object.settings.angleLines ?? []
            if let index = lines.indices.min(by: { gap(point, lines[$0]) < gap(point, lines[$1]) }), gap(point, lines[index]) <= reach { return (object.id, index) }
        }
        return nil
    }
    /// How far `p` is from a two-point line.
    private func gap(_ p: Point, _ line: [Point]) -> Double { p.distance(to: AreaGeometry.projection(p, line[0], line[1])) }
    /// Branching: the objects being branched, and the start and end points given so far (nil where Return let
    /// OpenHoop choose).
    var branchTargets: Set<UUID> = []
    @Published var branchPoints: [Point?] = []
    /// Starts Branching on the selection: next come the clicks for its start and end.
    func startBranching() {
        let targets = editableSelection.filter { id in design.objects.contains { $0.id == id && [.run, .satin, .fill].contains($0.kind) } }
        guard targets.count >= 2 else { status = "Select two or more fills, satins or lines to branch."; return }
        branchTargets = targets; branchPoints = []; tool = .branch
        status = "Branching · Click where the branch should start (Return lets OpenHoop choose) · Esc cancels"
    }
    /// Takes the branch's start, then its end (nil: Return, let OpenHoop choose), then branches the objects as one
    /// undoable edit and selects them.
    func addBranchPoint(_ point: Point?) {
        branchPoints.append(point)
        guard branchPoints.count == 2 else { status = "Now click where it should end (Return lets OpenHoop choose) · Esc cancels"; return }
        let (entry, exit) = (branchPoints[0], branchPoints[1])
        branchPoints = []; tool = .select
        var next = design
        do {
            let ids = try next.branch(branchTargets, entry: entry, exit: exit)
            guard !ids.isEmpty else { status = "Select two or more unlocked fills, satins or lines to branch."; return }
            guard edit("Branching", { $0 = next }) else { return }
            selection = Set(ids); selectedNode = nil
            status = "Branched \(ids.count) objects in \(next.objects.first { $0.id == ids[0] }?.color.name ?? "one thread"). Where they touch, the needle travels inside them instead of trimming. Ungroup to undo the branch."
        } catch { status = error.localizedDescription }
    }
    // MARK: Paint stitches (paint-by-numbers auto-digitizing)
    /// While painting: the traced picture (its patches and the stitch auto-digitize suggests for each), the stitch
    /// set by hand for a patch (by its index; patches not in here keep the suggestion), the brush, and whether the
    /// stitches are being made.
    @Published var stitchPaint: AutoDigitizeTrace?
    @Published var paintChoices: [Int: PatchStitch] = [:]
    /// The choices painting started with (each color's stitch from the Auto-Digitize window), which Reset puts back.
    var paintStart: [Int: PatchStitch] = [:]
    @Published var paintBrush: PatchStitch = .tatami
    @Published var paintBuilding = false
    /// Starts Paint Stitches on a traced picture: patches in `choices` (by index) start with that stitch, the rest
    /// with auto-digitize's.
    func startStitchPaint(_ trace: AutoDigitizeTrace, choices: [Int: PatchStitch] = [:]) {
        tool = .paintStitches; stitchPaint = trace; paintChoices = choices; paintStart = choices; paintBuilding = false; selection = []; selectedNode = nil
        status = "Paint stitches · Pick a stitch in Properties, then click or drag over parts · Return adds the stitches · Esc cancels"
    }
    /// The stitch patch `index` will get: the one painted on it, or auto-digitize's.
    func paintedStitch(_ index: Int) -> PatchStitch { paintChoices[index] ?? stitchPaint?.patches[index].suggested ?? .tatami }
    /// Gives the patch at `point` (in mm) the brush's stitch. Painting a patch back to its suggestion clears it, so
    /// "set by hand" counts only real changes.
    func paintPatch(at point: Point) {
        guard let trace = stitchPaint, !paintBuilding, let index = trace.patch(at: point) else { return }
        let choice: PatchStitch? = paintBrush == trace.patches[index].suggested ? nil : paintBrush
        if paintChoices[index] != choice { paintChoices[index] = choice }
    }
    /// Makes the painted stitches (in the background, as it can take a second or two on a big picture) and adds them
    /// as one step you can undo.
    func applyStitchPaint() {
        guard let trace = stitchPaint, !paintBuilding else { return }
        paintBuilding = true; status = "Making the stitches…"
        let choices = paintChoices
        Task {
            let result = await Task.detached(priority: .userInitiated) { Result { try trace.build(choices) } }.value
            guard stitchPaint != nil, paintBuilding else { return }   // cancelled while the stitches were made
            paintBuilding = false
            do { try addAutoDigitized(result.get()) } catch { status = error.localizedDescription }
        }
    }
    /// Adds auto-digitized stitches over the picture as one step you can undo, selects them and goes back to Select.
    func addAutoDigitized(_ result: AutoDigitizeResult) throws {
        var candidate = design; candidate.objects += result.objects.map(design.withFabric); try candidate.validate()
        edit("Auto-Digitize Artwork") { $0 = candidate }
        selection = Set(result.objects.map(\.id)); selectedNode = nil; tool = .select; focusCanvas()
        status = "Added \(result.objects.count) parts over your image. Press \(Preferences.shared.key(.artwork)) to hide the image and check the shapes."
    }

    /// Wreath: the objects being repeated, the center clicked on the canvas (nil until the first click), how many
    /// copies go round (counting the originals) and whether every other one is mirrored (kaleidoscope).
    var wreathTargets: Set<UUID> = []
    @Published var wreathCenter: Point?
    @Published var wreathCopies = 8
    @Published var wreathMirrored = false { didSet { if wreathMirrored && wreathCopies % 2 == 1 { wreathCopies += 1 } } }   // mirrored copies pair up
    /// Starts the Wreath tool on the selection: next comes the click for its center.
    func startWreath() {
        let targets = editableSelection
        guard !targets.isEmpty else { status = "Select the objects to repeat round the wreath."; return }
        wreathTargets = targets; wreathCenter = nil; tool = .wreath
        status = "Wreath · Click the center to repeat the selection round · Esc cancels"
    }
    /// The design as the wreath would leave it, for the preview on the canvas; nil before the center is clicked.
    var wreathPreview: Design? {
        guard tool == .wreath, let center = wreathCenter else { return nil }
        var next = design
        return (try? next.wreath(wreathTargets, copies: wreathCopies, around: center, mirrored: wreathMirrored)) == nil ? nil : next
    }
    /// Makes the wreath as one undoable edit, selects it and goes back to Select.
    func applyWreath() {
        guard let center = wreathCenter else { status = "Click the wreath's center on the canvas first."; return }
        var next = design
        do {
            let ids = try next.wreath(wreathTargets, copies: wreathCopies, around: center, mirrored: wreathMirrored)
            guard edit(wreathMirrored ? "Kaleidoscope" : "Wreath", { $0 = next }) else { return }
            selection = Set(ids); selectedNode = nil; wreathCenter = nil; tool = .select
            status = "\(wreathMirrored ? "Kaleidoscope" : "Wreath") of \(wreathCopies), grouped. It sews one thread color at a time round the circle, so it changes thread no more often than the original."
        } catch { status = error.localizedDescription }
    }
    /// Scatter: the shapes being scattered, the closed shape they're scattered in, and the choices (ScatterSettings).
    var scatterTargets: Set<UUID> = [], scatterArea: UUID?
    @Published var scatterSettings = ScatterSettings()
    /// The last preview worked out, and what it was worked out from, so the canvas doesn't place every copy again
    /// each time it draws.
    private var scatterCache: (settings: ScatterSettings, design: Design, result: (design: Design, placed: Int)?)?
    /// The shapes and the area for Scatter: the selection's largest closed shape as the area, and everything else
    /// selected as the shapes to scatter; nil without both.
    var shapesAndArea: (shapes: Set<UUID>, area: UUID)? {
        let chosen = design.objects.filter { selection.contains($0.id) && !$0.locked }
        let areas = chosen.compactMap { o -> (id: UUID, size: Double)? in
            guard o.areaRings != nil, let b = design.bounds(of: [o.id]) else { return nil }
            return (o.id, (b.max.x - b.min.x) * (b.max.y - b.min.y))
        }
        guard chosen.count >= 2, let area = areas.max(by: { $0.size < $1.size }) else { return nil }
        return (Set(chosen.map(\.id)).subtracting([area.id]), area.id)
    }
    /// Starts Scatter on the selection: the preview shows straight away, and Properties holds the choices.
    func startScatter() {
        guard let pair = shapesAndArea else { status = "Select the shapes to scatter and a closed shape to scatter them in (Shift-click to select them all), then choose \(CommandID.scatter.title)."; return }
        scatterTargets = pair.shapes; scatterArea = pair.area; scatterCache = nil; tool = .scatter
        status = "Scatter · Set the copies in Properties; Shuffle for another layout · Return or Apply makes it · Esc cancels"
    }
    /// The design as Scatter would leave it, and how many copies fit, for the preview; nil when it can't be done.
    var scatterPreview: (design: Design, placed: Int)? {
        guard tool == .scatter, let area = scatterArea else { return nil }
        if let cache = scatterCache, cache.settings == scatterSettings, cache.design == design { return cache.result }
        var next = design
        let result = (try? next.scatter(scatterTargets, inside: area, scatterSettings)).map { (next, $0.placed) }
        scatterCache = (scatterSettings, design, result)
        return result
    }
    /// Makes the scatter as one undoable edit, selects the copies and goes back to Select.
    func applyScatter() {
        guard let area = scatterArea else { return }
        var next = design
        do {
            let result = try next.scatter(scatterTargets, inside: area, scatterSettings)
            guard edit(CommandID.scatter.title, { $0 = next }) else { return }
            selection = Set(result.ids); selectedNode = nil; scatterArea = nil; scatterCache = nil; tool = .select
            let short = result.placed < scatterSettings.copies ? " (only \(result.placed) of \(scatterSettings.copies) fit)" : ""
            status = "Scattered \(result.placed) copies\(short), grouped. The shape they were scattered in was used up; Undo brings it back."
        } catch { status = error.localizedDescription }
    }
    /// Knife: cuts the selected objects (or, with nothing selected, everything on show) along the line just drawn,
    /// as one undoable edit, and selects the pieces. The Knife stays on for the next cut.
    func cutAlongDraft() {
        guard draft.count >= 2 else { status = "Click at least two points across what to cut, then press Return."; return }
        let line = RunningEngine.flatten(draft).flatMap { $0 }
        let targets = selection.isEmpty ? Set(design.objects.filter { isShown($0) && !$0.locked }.map(\.id)) : editableSelection
        var next = design
        do {
            let pieces = try next.cut(targets, along: line)
            draft = []
            guard !pieces.isEmpty else { status = "Nothing was cut: draw the line right across a shape, from outside it to outside it."; return }
            guard edit("Knife", { $0 = next }) else { return }
            selection = Set(pieces); selectedNode = nil
            status = "Cut into \(pieces.count) pieces, each keeping its stitch settings and color. Draw another line, or press Esc when done."
        } catch { status = error.localizedDescription }
    }
    /// Adds the shape just dragged out with the Rectangle, Ellipse or Basic Shapes tool (its outline is in `draft`),
    /// with the Closed Shape stitch on it.
    func finishShape(_ shape:BasicShape) {
        guard !hasVersionMismatch,draft.count>=3 else{draft=[];return}
        let shapes=Preferences.shared.shapes
        do {
            let holes=ShapeGeometry.holes(shape,around:draft,settings:shapes)   // a frame's open middle
            let made=try ShapeStitching.closedShape(draft,holes:holes,fill:shapes.closedFill,outline:shapes.closedOutline,satinWidth:satinLineWidth,name:"\(shape.title) \(design.objects.count+1)",color:currentColor)
            addDrawn(made,action:"Draw \(shape.title)")
        } catch {draft=[];status=error.localizedDescription}
    }
    /// A freehand stroke let go: smooths it to a few nodes and adds it like an Open or Closed Shape. Too short a
    /// stroke (a click, or a wobble) adds nothing.
    func finishFreehand(_ points:[Point]) {
        draft=FreehandStroke.nodes(points,closed:tool == .freehandClosed)
        if draft.count < (tool == .freehandClosed ? 3:2) {draft=[];status="Press and drag to draw freehand: the line follows the pointer until you let go.";return}
        finishPath()
    }
    /// The width (mm) of satin lines and satin outlines drawn with the shape tools.
    private var satinLineWidth:Double {Preferences.shared.data.satinLineWidth ?? SatinLine.defaultWidth}
    /// Adds newly drawn objects (a shape, or a shape's fill and its outline) with Settings' starting values and the design's fabric values,
    /// selects them and clears the draft.
    private func addDrawn(_ objects:[RunObject],action:String) {
        let objects=objects.map{design.withFabric(Preferences.shared.withNewObjectDefaults($0))}
        edit(action){$0.objects+=objects}
        draft=[];selection=Set(objects.map(\.id));selectedNode=nil
        stayInTool(after:"\(objects[0].name)\(objects.count>1 ? " and its outline" : "") added")
    }
    /// After a shape or line is finished: the tool stays on, so the next drag or click draws another, with what was
    /// just drawn selected (Properties shows it). Esc, or picking another tool, goes back to Select.
    private func stayInTool(after added:String) {
        status="\(added) and selected. Draw another, or press Esc to go back to Select."
    }
    func resizeSelection(width:Double?=nil,height:Double?=nil) {
        let points=design.objects.filter{selection.contains($0.id) && !$0.locked}.flatMap{$0.outlinePaths.flatMap{$0}}
        guard let x0=points.map(\.x).min(),let x1=points.map(\.x).max(),let y0=points.map(\.y).min(),let y1=points.map(\.y).max() else{return}
        let sx=width.map{$0/max(0.001,x1-x0)} ?? 1,sy=height.map{$0/max(0.001,y1-y0)} ?? 1,center=Point((x0+x1)/2,(y0+y1)/2)
        if design.objects.contains(where:{selection.contains($0.id) && $0.kind == .raw}){status="Resizing imported stitches changes density and stitch lengths; stitches are not regenerated."}
        let resized=Self.scaling(design,ids:editableSelection,about:center,sx:sx,sy:sy)
        edit("Resize Objects"){$0=resized}
    }
    /// `design` with the unlocked objects in `ids` scaled by `sx` across and `sy` up, about `anchor` (mm): their
    /// shapes and points, hand-edited stitches, and a fill's angle, so its rows keep their direction on the cloth.
    static func scaling(_ design:Design,ids:Set<UUID>,about anchor:Point,sx:Double,sy:Double) -> Design {
        var result=design
        for index in result.objects.indices where ids.contains(result.objects[index].id) && !result.objects[index].locked {
            result.objects[index].transform{p in let q=p-anchor;return anchor+Point(q.x*sx,q.y*sy)}
            if result.objects[index].kind == .fill {let r=result.objects[index].settings.angle * .pi/180;result.objects[index].digitizing?.angle=atan2(sin(r)*sy,cos(r)*sx)*180 / .pi}
            result.objects[index].refreshStitchEdits()   // edited stitches were resized with it
        }
        return result
    }
    /// The selected objects that edits change (locked ones stay put).
    var editableSelection: Set<UUID> { Set(design.objects.filter { selection.contains($0.id) && !$0.locked }.map(\.id)) }
    /// Remove Overlaps: cuts the selected fills (every fill when nothing is selected) where shapes sewn after them
    /// cover them, once, as one undoable step (Design.removeOverlaps). Moving what's on top later leaves them as cut.
    func removeOverlaps() {
        let scope = selection.isEmpty ? Set(design.objects.map(\.id)) : selection
        var next = design
        do {
            let result = try next.removeOverlaps(in: scope)
            guard !result.pieces.isEmpty || !result.removed.isEmpty else {
                status = "Nothing sewn on top overlaps \(selection.isEmpty ? "any fill" : "the selected fills"). Only fills can leave out what's on top of them."; return
            }
            guard edit("Remove Overlaps", { $0 = next }) else { return }
            // A selected fill that was cut stays selected as its pieces.
            if !selection.isEmpty { selection = selection.filter { id in next.objects.contains { $0.id == id } }.union(result.pieces) }
            let gone = result.removed.isEmpty ? "" : " \(result.removed.joined(separator: ", ")) \(result.removed.count == 1 ? "was" : "were") covered completely, so \(result.removed.count == 1 ? "it was" : "they were") removed."
            status = "Overlaps removed: fills now stop \(OverlapCutout.tuck.formatted()) mm under the shapes on top and stay that way if you move them. Undo puts them back." + gone
        } catch { status = error.localizedDescription }
    }
    /// Recognize Objects: turns the selected imported stitch blocks into fills and satin columns, as one undoable
    /// step (Design.recognizeObjects), selects what they became, and says what was found.
    func recognizeObjects() {
        let blocks = Set(design.objects.filter { editableSelection.contains($0.id) && $0.kind == .raw }.map(\.id))
        guard !blocks.isEmpty else { status = "Select imported stitches first: a design opened or imported from a machine file."; return }
        var next = design
        let found = next.recognizeObjects(blocks)
        guard found.foundAny else { status = "No fills or satin columns found in the selected stitches, so they stay as they are."; return }
        let before = Set(design.objects.map(\.id))
        guard edit("Recognize Objects", { $0 = next }) else { return }
        selection = Set(next.objects.map(\.id)).subtracting(before); selectedNode = nil
        func count(_ n: Int, _ word: String) -> String { "\(n) \(word)\(n == 1 ? "" : "s")" }
        let kept = found.keptStitches == 0 ? "" : " \(found.keptStitches) stitch\(found.keptStitches == 1 ? "" : "es") that are neither stay as imported stitches."
        status = "Recognized \(count(found.fills, "fill")) and \(count(found.satins, "satin column")). They resize at the same density, with their own underlay." + kept
    }
    /// Moves the selection so the center of its box lands at the given x and/or y (mm), as one undoable edit.
    func moveSelection(centerX: Double? = nil, centerY: Double? = nil) {
        let ids = editableSelection
        guard let box = design.bounds(of: ids) else { return }
        let delta = Point(centerX.map { $0 - (box.min.x + box.max.x) / 2 } ?? 0, centerY.map { $0 - (box.min.y + box.max.y) / 2 } ?? 0)
        guard delta != Point(0, 0) else { return }
        edit("Move Objects") { $0.move(ids, by: delta) }
    }
    /// Turns the selection by any angle (positive is counterclockwise) around the center of its box, as one
    /// undoable edit. Fill rows turn with it.
    func rotateSelection(by degrees: Double) {
        let ids = editableSelection
        guard degrees != 0, let box = design.bounds(of: ids) else { return }
        edit("Rotate Objects") { $0.rotate(ids, by: degrees, around: (box.min + box.max) * 0.5) }
    }
    /// Skews the selection by `degrees` around the middle of its box, as one undoable edit.
    func skewSelection(by degrees: Double) {
        let ids = editableSelection
        guard degrees != 0, let box = design.bounds(of: ids) else { return }
        edit("Skew Objects") { $0.skew(ids, by: degrees, around: (box.min + box.max) * 0.5) }
    }
    /// Mirrors or rotates the selection (by 90°) around the center of its bounds, as one undoable edit.
    /// Locked objects don't move, so they are left out of the pivot too (matching resizeSelection).
    func mirrorOrRotateSelection(_ command: CommandID) {
        let selected = design.objects.filter { selection.contains($0.id) && !$0.locked }.flatMap{$0.kind == .raw ? $0.outlinePaths.flatMap{$0}:$0.allNodes.map(\.point)}
        guard let first = selected.first else { return }
        let center = Point(((selected.map(\.x).min() ?? first.x) + (selected.map(\.x).max() ?? first.x)) / 2, ((selected.map(\.y).min() ?? first.y) + (selected.map(\.y).max() ?? first.y)) / 2)
        editSelected(command.title) { object in
            object.transform {point in
                let p=point-center
                let q=command == .mirrorH ? Point(-p.x,p.y) : command == .mirrorV ? Point(p.x,-p.y) : command == .rotateLeft ? Point(-p.y,p.x) : Point(p.y,-p.x)
                return q+center
            }
            if object.kind == .fill {
                let a=object.settings.angle
                let angle=command == .mirrorH ? 180-a : command == .mirrorV ? -a : command == .rotateLeft ? a+90:a-90
                object.digitizing?.angle=(angle+540).truncatingRemainder(dividingBy:360)-180
            }
            object.refreshStitchEdits()   // edited stitches were mirrored or turned with it
        }
    }
    /// The object clicked last: where a Shift-click range in the object lists starts.
    private var selectionAnchor: UUID?
    /// Selects an object, or its whole group unless `single` (Option-click) asks for just that one. Lettering is
    /// always selected whole: it's one object, and Edit Nodes moves its letters (Break Apart splits it).
    /// `extend` (Shift-click on the canvas, ⌘-click in the lists) adds it to, or removes it from, the current selection.
    func select(_ id: UUID, extend: Bool = false, single: Bool = false) {
        selectedNode=nil
        let members = single && !isLettering(id) ? [id] : design.groupMembers(of: id)
        if extend { if selection.contains(id) { selection.subtract(members) } else { selection.formUnion(members) } }
        else { selection = members }
        selectionAnchor = id
        focusCanvas()
    }
    /// Option-click with Select: steps one group in. From the outermost group (what a click selects) to the group
    /// inside it that holds `id`, then the next one in, and so on down to `id` itself, where it stays. From anything
    /// else it starts one in from the outermost; in a plain group, that's `id` itself, as Option-click always picked.
    /// Lettering stops at its own group: it's one object (Break Apart splits it).
    func selectStepping(into id: UUID) {
        var levels = design.groupLevels(of: id)
        if isLettering(id), levels.count > 1 { levels.removeLast() }
        let next = levels.firstIndex(of: selection).map { min($0 + 1, levels.count - 1) } ?? min(1, levels.count - 1)
        selectedNode = nil
        selection = levels[next]
        selectionAnchor = id
        focusCanvas()
    }
    /// Shift-click in the object lists: selects every object in sewing order from the one clicked last through `id`,
    /// with their whole groups unless `single`. With no earlier click to start from, it selects just `id`.
    func selectRange(to id: UUID, single: Bool = false) {
        let ids = design.objects.map(\.id)
        guard let anchor = selectionAnchor, let from = ids.firstIndex(of: anchor), let to = ids.firstIndex(of: id) else { select(id, single: single); return }
        selectedNode = nil
        selection = Set(ids[min(from, to)...max(from, to)].flatMap { single && !isLettering($0) ? [$0] : design.groupMembers(of: $0) })
        focusCanvas()   // the anchor stays put, so the next Shift-click redraws the range from the same object
    }
    /// A click on a row of the object lists: Shift-click selects a range in sewing order, ⌘- or Control-click
    /// adds or removes one, and Option-click (or `single`, for a row inside an opened group) picks one group member.
    /// `flags` are the keys held (those held now, unless a test passes its own).
    func listClick(_ id: UUID, single: Bool = false, flags: NSEvent.ModifierFlags = NSEvent.modifierFlags) {
        let single = single || flags.contains(.option)
        if flags.contains(.shift) { selectRange(to: id, single: single) } else { select(id, extend: !flags.isDisjoint(with: [.command, .control]), single: single) }
    }
    /// Auto Start Points: each object starts where the previous one finishes, shortening travel between parts.
    /// Works in the background, then applies the result as one undoable edit and reports the travel saved.
    func autoStartPoints() {
        guard !hasVersionMismatch, draft.isEmpty else { status = "Finish the current path and regenerate older projects first."; return }
        let snapshot = design, startRevision = revision, before = StitchEngine.travelLength(plan)
        status = "Working out start points…"
        Task {
            do {
                let (next, after) = try await Task.detached(priority: .userInitiated) {
                    let next = try StitchEngine.autoStartPoints(snapshot)
                    return (next, StitchEngine.travelLength(try StitchEngine.compile(next)))
                }.value
                guard startRevision == revision else { status = "The design changed meanwhile. Run Auto Start Points again."; return }
                guard next != design else { status = "Start points already follow the sewing order."; return }
                edit("Auto Start Points") { $0 = next }
                let unit = Preferences.shared.unit
                status = "Start points set. Travel between parts: \(unit.text(before, decimals: 0)) → \(unit.text(after, decimals: 0)). Adjust any with the Start & End tool."
            } catch { status = error.localizedDescription }
        }
    }
    /// Removes the start and end points from the selected objects, as one undoable edit.
    func clearStartEnd() {
        guard design.objects.contains(where: { selection.contains($0.id) && ($0.entry != nil || $0.exit != nil) }) else {
            status = "The selection has no start or end points to clear."; return
        }
        let words = Set(design.objects.filter { selection.contains($0.id) }.compactMap { $0.lettering?.id })
        edit("Clear Start & End") { design in
            for i in design.objects.indices where self.selection.contains(design.objects[i].id) && !design.objects[i].locked { design.objects[i].entry = nil; design.objects[i].exit = nil }
            for id in words { design.setLetteringStart(id, nil); design.setLetteringEnd(id, nil) }   // and lettering's recipe
        }
        status = "Start and end points cleared. The selection sews in its default order again."
    }
    /// Puts the selected objects (two or more) into one new group, as one undoable edit.
    func groupSelection() {
        guard selection.count >= 2 else { status = "Select two or more objects to group."; return }
        edit("Group") { design in design.groupObjects(selection) }
        status = "Grouped \(selection.count) objects. Click any of them to select the group; Option-click steps in, one group at a time."
    }
    /// Removes every group that has a selected member. Ungrouped letters become plain shapes: they forget their
    /// lettering recipe, since editing the text would pull them back together.
    func ungroupSelection() {
        // Lettering stays one object: Ungroup leaves its own group alone (Break Apart is the way to split it).
        let chosen = design.objects.filter { selection.contains($0.id) }
        let letteringGroups = Set(chosen.filter { $0.lettering != nil && $0.outerGroups == nil }.compactMap(\.groupID))
        let title = CommandID.breakApartLettering.title, key = Preferences.shared.label(.breakApartLettering)
        let breakApart = key.isEmpty ? title : "\(title) (\(key))"
        var trial = design
        guard trial.ungroupObjects(selection).ungrouped else {
            status = letteringGroups.isEmpty ? "The selection isn't grouped." : "Lettering stays one object. To turn it into separate shapes, use \(breakApart)."
            return
        }
        var hadMonogram = false
        edit("Ungroup") { design in hadMonogram = design.ungroupObjects(selection).hadMonogram }
        status = "Ungrouped. Objects keep their place in the sewing order." + (hadMonogram ? " The monogram's parts are now plain shapes; it can't be edited as a monogram any more." : "")
            + (letteringGroups.isEmpty ? "" : " Lettering stays one object; use \(breakApart) to split it.")
    }
    /// The lettering, when the selection is exactly one piece of lettering (all its letters).
    var selectedLettering: LetteringSpec? {
        let chosen = design.objects.filter { selection.contains($0.id) }
        guard let spec = chosen.first?.lettering, chosen.allSatisfy({ $0.lettering?.id == spec.id }) else { return nil }
        return spec
    }
    /// The fill and the line, when the selection is exactly one unlocked fill and one unlocked open line (the pair
    /// Use Line as Fill Guide links).
    var fillAndGuideLine: (fill: UUID, line: UUID)? {
        let chosen = design.objects.filter { selection.contains($0.id) && !$0.locked }
        guard chosen.count == 2, selection.count == 2, let fill = chosen.first(where: { $0.kind == .fill }),
              let line = chosen.first(where: { [.run, .vector].contains($0.kind) && !$0.closed && $0.lettering == nil && $0.monogram == nil }) else { return nil }
        return (fill.id, line.id)
    }
    /// Use Line as Fill Guide: links the selected line to the selected fill as one undoable step, or says what to
    /// select.
    func useSelectedLineAsFillGuide() {
        guard let pair = fillAndGuideLine else { status = "Select a fill and an open line drawn over it (Shift-click to select both), then choose \(CommandID.useAsFillGuide.title)."; return }
        do {
            var next = design; try next.useAsFillGuide(line: pair.line, fill: pair.fill)
            edit(CommandID.useAsFillGuide.title) { $0 = next }
            selection = [pair.fill, pair.line]
            let key = Preferences.shared.label(.nodeTool)
            status = "The line now guides the fill: its rows follow it, and it doesn't sew. Reshape the dashed guide with Edit Nodes\(key.isEmpty ? "" : " (\(key))") and the rows follow."
        } catch { status = error.localizedDescription }
    }
    /// The lettering and the line, when the selection is all the letters of one unlocked piece of lettering and one
    /// unlocked open line (the pair Put Lettering on Line links).
    var letteringAndLine: (lettering: UUID, line: UUID)? {
        let chosen = design.objects.filter { selection.contains($0.id) }
        let lines = chosen.filter { $0.lettering == nil }
        guard lines.count == 1, let line = lines.first, [.run, .vector].contains(line.kind), !line.closed, line.monogram == nil, !line.locked,
              let spec = chosen.first(where: { $0.lettering != nil })?.lettering,
              chosen.allSatisfy({ $0.lettering == nil || $0.lettering?.id == spec.id }) else { return nil }
        return (spec.id, line.id)
    }
    /// Put Lettering on Line: sets the selected lettering along the selected line as one undoable step, or says what
    /// to select.
    func putSelectedLetteringOnLine() {
        guard let pair = letteringAndLine else { status = "Select some lettering and an open line (Shift-click to select both), then choose \(CommandID.putLetteringOnLine.title)."; return }
        do {
            var next = design; try next.putLettering(pair.lettering, onLine: pair.line, embroideryFonts: EmbroideryFontLibrary.fonts)
            edit(CommandID.putLetteringOnLine.title) { $0 = next }
            selection = Set(design.objects.filter { $0.lettering?.id == pair.lettering || $0.id == pair.line }.map(\.id)); selectedNode = nil
            let key = Preferences.shared.label(.nodeTool)
            status = "The lettering now sits along the line, which doesn't sew. Reshape the dashed line with Edit Nodes\(key.isEmpty ? "" : " (\(key))") and the letters follow."
        } catch { status = error.localizedDescription }
    }
    /// The shapes and the line for Copies Along Line: the selection's longest open line (one that isn't lettering or
    /// already a guide), and everything else selected as the shapes to repeat; nil without both.
    var shapesAndLine: (shapes: Set<UUID>, line: UUID)? {
        let chosen = design.objects.filter { selection.contains($0.id) && !$0.locked }
        let lines = chosen.filter { [.run, .vector].contains($0.kind) && !$0.closed && $0.lettering == nil && $0.monogram == nil && $0.guideFor == nil && $0.repeatCopy == nil }
        func length(_ o: RunObject) -> Double { let p = o.outlinePaths.first ?? []; return zip(p, p.dropFirst()).reduce(0) { $0 + $1.0.distance(to: $1.1) } }
        guard chosen.count >= 2, let line = lines.max(by: { length($0) < length($1) }) else { return nil }
        return (Set(chosen.map(\.id)).subtracting([line.id]), line.id)
    }
    /// Copies Along Line: sets copies of the selected shapes along the selected line as one undoable step, and
    /// selects them, or says what to select.
    func repeatSelectionAlongLine() {
        guard let pair = shapesAndLine else { status = "Select the shapes to repeat and an open line (Shift-click to select them all), then choose \(CommandID.repeatAlongLine.title)."; return }
        do {
            var next = design; let id = try next.repeatAlongLine(pair.shapes.union([pair.line]), line: pair.line)
            edit(CommandID.repeatAlongLine.title) { $0 = next }
            selection = Set(design.objects.filter { $0.repeatCopy?.id == id || $0.lineRepeat?.id == id }.map(\.id)); selectedNode = nil
            let key = Preferences.shared.label(.nodeTool)
            status = "Copies now sit along the line, which doesn't sew. Set how many in Properties; reshape the dashed line with Edit Nodes\(key.isEmpty ? "" : " (\(key))") and they follow."
        } catch { status = error.localizedDescription }
    }
    /// True when `id` is a letter of a piece of lettering.
    func isLettering(_ id: UUID) -> Bool { design.objects.first { $0.id == id }?.lettering != nil }
    /// Break Apart: splits the selected lettering, monograms and copies along a line into plain shapes (still grouped,
    /// so they move together until ungrouped), and gives each hole of a selected fill a fill of its own
    /// (Design.breakApart). One undoable step; the new hole fills are added to the selection.
    func breakApart() {
        var next = design
        let result = next.breakApart(selection)
        guard !result.isEmpty else { status = "Select lettering, a monogram, copies along a line, or a fill with holes to break apart."; return }
        guard edit(CommandID.breakApartLettering.title, { $0 = next }) else { return }
        selection.formUnion(result.holeFills)
        var done: [String] = []
        if result.lettering > 0 { done.append(result.lettering == 1 ? "the lettering is now separate letters" : "\(result.lettering) pieces of lettering are now separate letters") }
        if result.monograms > 0 { done.append(result.monograms == 1 ? "the monogram is now plain shapes" : "\(result.monograms) monograms are now plain shapes") }
        if result.copies > 0 { done.append("the copies along a line are now ordinary objects") }
        if !result.holeFills.isEmpty { done.append(result.holeFills.count == 1 ? "the hole has a fill of its own" : "each of \(result.holeFills.count) holes has a fill of its own") }
        status = "Broken apart: " + done.joined(separator: "; ") + ". Edit Nodes reshapes each piece; Ungroup separates grouped ones."
    }
    /// Add Lettering's click: new lettering in the last font and size used, centered on `point`, as one step you can
    /// undo. It's selected and its text box in Properties is ready to type over.
    func addLettering(at point: Point) {
        guard !hasVersionMismatch, draft.isEmpty else { status = "Finish the current path and regenerate older projects before adding lettering."; return }
        var spec = LetteringDefaults.next()
        spec.anchor = point; spec.alongMarker = point + Point(10, 0); spec.upMarker = point + Point(0, 10)
        do {
            let letters = try spec.build(color: currentColor, embroideryFonts: EmbroideryFontLibrary.fonts)
            var candidate = design; candidate.objects += letters.objects; try candidate.validate()
            guard edit("Add Lettering", { $0 = candidate }) else { return }
            selection = Set(letters.objects.map(\.id)); selectedNode = nil; tool = .select
            focusLetteringText()
            status = "Type your text. In Properties, click a font and press ↑ ↓ to try others; drag the letters to move them."
        } catch { status = error.localizedDescription }
    }
    /// Asks Properties (shown if it was hidden) to put the keyboard in the selected lettering's text box, with the
    /// text selected so typing replaces it.
    func focusLetteringText() {
        Preferences.shared.updatePanels { $0.show(.properties) }
        letteringTextFocusRequested = true
    }
    /// Rebuilds the lettering with `spec.id` from `spec` (new text, font, size, spacing, baseline or letter nudges),
    /// in the same place and thread, as one undoable step, and selects it. Says why in the status line and returns
    /// false if it can't be built.
    /// Changes with the same `run` in a row undo as one step.
    @discardableResult func rebuildLettering(_ spec: LetteringSpec, action: String = "Edit Lettering", run: String? = nil) -> Bool {
        let old = design.letteringObjects(spec.id)
        guard let color = old.first?.color else { return false }
        guard !old.contains(where: \.locked) else { status = "Unlock the letters before editing the lettering."; return false }
        do {
            let letters = try spec.build(color: color, embroideryFonts: EmbroideryFontLibrary.fonts)
            var candidate = design
            let ids = candidate.replaceLettering(spec.id, with: letters, embroideryFonts: EmbroideryFontLibrary.fonts)
            try candidate.validate()
            edit(action, run: run) { $0 = candidate }
            selection = Set(ids); selectedNode = nil
            LetteringDefaults.remember(spec)
            if let warning = letters.warnings.first { status = warning }
            return true
        } catch { status = error.localizedDescription; return false }
    }
    /// Add Monogram: a new monogram with the choices used last, in the middle of the hoop and the current thread, as
    /// one step you can undo. It's selected, and its Initials box in Properties is ready to type over; its font,
    /// layout, ornaments and border are chosen there too.
    func addMonogram() {
        guard !hasVersionMismatch, draft.isEmpty else { status = "Finish the current path and regenerate older projects before adding a monogram."; return }
        let spec = MonogramDefaults.next()
        do {
            let made = try spec.build(color: currentColor, embroideryFonts: EmbroideryFontLibrary.fonts)
            var candidate = design; candidate.objects += made.objects; try candidate.validate()
            guard edit("Add Monogram", { $0 = candidate }) else { return }
            selection = Set(made.objects.map(\.id)); selectedNode = nil; tool = .select
            focusMonogramInitials()
            status = made.notes.first ?? "Type the initials. Pick the font, layout, ornaments and border in Properties; drag the monogram to move it."
        } catch { status = error.localizedDescription }
    }
    /// Asks Properties (shown if it was hidden) to put the keyboard in the selected monogram's Initials box, with
    /// the initials selected so typing replaces them.
    func focusMonogramInitials() {
        Preferences.shared.updatePanels { $0.show(.properties) }
        monogramInitialsFocusRequested = true
    }
    /// Rebuilds the monogram with `spec.id` from `spec` (new initials, font, height, layout, ornaments or border), in
    /// the same place, sewing-order position and threads, as one undoable step, and selects it. Says why in the
    /// status line and returns false if it can't be built. Changes with the same `run` in a row undo as one step.
    @discardableResult func rebuildMonogram(_ spec: MonogramSpec, action: String = "Edit Monogram", run: String? = nil) -> Bool {
        let old = design.monogramObjects(spec.id)
        guard let color = old.first?.color else { return false }
        guard !old.contains(where: \.locked) else { status = "Unlock the monogram before changing it."; return false }
        do {
            let made = try spec.build(color: color, embroideryFonts: EmbroideryFontLibrary.fonts)
            var candidate = design
            let ids = candidate.replaceMonogram(spec.id, with: made.objects)
            try candidate.validate()
            guard edit(action, run: run, { $0 = candidate }) else { return false }
            selection = Set(ids); selectedNode = nil
            MonogramDefaults.remember(spec)
            if let note = made.notes.first { status = note }
            return true
        } catch { status = error.localizedDescription; return false }
    }
    /// Copies the selection 3 mm down-right and selects the copies. Copied groups become new, separate groups,
    /// and copied lettering becomes separate lettering that can be edited on its own.
    func duplicateSelection() {
        var ids: Set<UUID> = [], newGroups: [UUID: UUID] = [:], newLettering: [UUID: UUID] = [:], copies: [UUID: UUID] = [:]
        edit("Duplicate Objects") { design in
            for object in design.objects.filter({ selection.contains($0.id) }) {
                var copy = object; copy.id = UUID(); copy.name += " copy"; copy.locked = false; copies[object.id] = copy.id
                copy.transform{$0+Point(3,-3)}
                if let old = copy.groupID { if newGroups[old] == nil { newGroups[old] = UUID() }; copy.groupID = newGroups[old] }
                copy.outerGroups = copy.outerGroups?.map { old in if newGroups[old] == nil { newGroups[old] = UUID() }; return newGroups[old]! }
            if let old = copy.branchID { if newGroups[old] == nil { newGroups[old] = UUID() }; copy.branchID = newGroups[old] }   // a separate branch too
                if let old = copy.lettering?.id { if newLettering[old] == nil { newLettering[old] = UUID() }; copy.lettering?.id = newLettering[old]! }
                if let old = copy.monogram?.id { if newLettering[old] == nil { newLettering[old] = UUID() }; copy.monogram?.id = newLettering[old]! }   // a separate monogram too
                ids.insert(copy.id); design.objects.append(copy)
            }
            design.relinkCopiedGuides(copies.merging(newLettering) { a, _ in a })   // a copied guide line guides the copied fill or lettering
        }; selection = ids
    }
}

@MainActor final class DesignDocument: NSDocument {
    let state = EditorState()
    /// The stitches being worked out in the background: the plan, the objects that can't be sewn, and the error if any.
    private var generation: Task<(plan: StitchPlan, broken: Set<UUID>, error: String?), Error>?
    private var restoring = false
    /// `continues` and `fromStart`: the object being continued (EditorState.continuing), if any.
    private struct DraftSnapshot: Codable { var nodes: [PathNode]; var color: ThreadColor;var tool:Tool?;var holeTarget:UUID?;var continues:UUID?;var fromStart:Bool?
        /// Set when the draft is points being drawn into a closed outline (EditorState.drawingInto), not a line carried on.
        var leading:Int? }
    func draftDidChange() { if !restoring { updateChangeCount(.changeDone) } }
    override init() { super.init(); state.document = self; hasUndoManager = true }
    override class var autosavesInPlace: Bool { true }
    override class func canConcurrentlyReadDocuments(ofType typeName: String) -> Bool { false }
    /// A new or opened design joins the front design window as a tab, or gets a window of its own if none is open.
    override func makeWindowControllers() {
        if let host = EditorWindowController.tabHost() { host.addTab(for: self) } else { _ = EditorWindowController(document: self) }
        if !state.hasVersionMismatch { regenerate() }
        // A design that already has a reference picture or objects (an opened project, the sample) shows Sewing
        // order; a blank one leaves the Reference image tab the app opened on.
        if state.design.artwork != nil || !state.design.objects.isEmpty { Preferences.shared.updatePanels { $0.select(.sewingOrder) } }
    }
    /// Brings the design's tab forward (also when an already-open design is opened again).
    override func showWindows() {
        guard let host = EditorWindowController.host(of: self) else { super.showWindows(); return }
        if let pane = host.panes.first(where: { $0.document === self }) { host.select(pane) }
        host.showWindow(nil)
    }
    /// A closing design takes its tab out of the window first, so closing it never closes the other designs' window.
    override func close() {
        generation?.cancel()
        EditorWindowController.host(of: self)?.removeTab(for: self)
        super.close()
    }
    // Tabs show each design's name and an unsaved-changes dot, so they hear about both.
    override func updateChangeCount(_ change: NSDocument.ChangeType) {
        super.updateChangeCount(change)
        NotificationCenter.default.post(name: .designTabsChanged, object: self)
    }
    override func updateChangeCount(withToken changeCountToken: Any, for saveOperation: NSDocument.SaveOperationType) {
        super.updateChangeCount(withToken: changeCountToken, for: saveOperation)
        NotificationCenter.default.post(name: .designTabsChanged, object: self)
    }
    override var fileURL: URL? { didSet { NotificationCenter.default.post(name: .designTabsChanged, object: self) } }
    /// The `run` of the last change, when it had one. A change in the same run straight after it adds no undo step
    /// of its own, so Undo goes back to before the whole run.
    private var lastRun: String?
    /// Replace a snapshot once per gesture, so dragging creates one useful undo step. Returns false, changing
    /// nothing and saying why, when the result couldn't be saved (too many points in a shape, say), so the app never
    /// holds a design that its own Save would refuse.
    @discardableResult func replace(_ next: Design, action: String, run: String? = nil) -> Bool {
        guard next != state.design else { return true }
        let previous = state.design
        // Schema 5 marks projects using Bézier handles or start/end points, so older versions refuse them instead of losing them.
        var updated=next
        // The two layers of a color blend keep one shape and opposite angles: the one just changed passes it on.
        updated.syncBlends(from:previous)
        // Stitches edited by hand last only while their object stays as it was; a new shape or setting means fresh
        // stitches (Undo brings the edits back).
        let lost=updated.dropStaleStitchEdits()
        updated.keepArtworkPlace(from:state.design)   // the reference picture stays between the same objects
        updated.renameAfterStitches(from:state.design)   // "Zigzag 2" made a ripple is called "Ripple 2"
        // Guided fills and lettering on a line follow their guide lines' new shapes. Rebuilt letters are new objects,
        // so selected lettering stays selected by its lettering id.
        let selectedLettering = Set(updated.objects.filter { state.selection.contains($0.id) }.compactMap { $0.lettering?.id })
        // Copies along a line are new objects when built again too, so a selected set stays selected by its id.
        let selectedRepeats = Set(updated.objects.filter { state.selection.contains($0.id) }.compactMap { $0.repeatCopy?.id ?? $0.lineRepeat?.id })
        let guideProblems = updated.syncGuides(embroideryFonts: EmbroideryFontLibrary.fonts)
        if updated.engineVersion==Design.engineVersion{updated.schemaVersion=updated.needsSchemaTwentyFive ? 25:updated.needsSchemaTwentyFour ? 24:updated.needsSchemaTwentyTwo ? 22:updated.needsSchemaTwentyOne ? 21:updated.needsSchemaTwenty ? 20:updated.needsSchemaNineteen ? 19:updated.needsSchemaEighteen ? 18:updated.needsSchemaSeventeen ? 17:updated.needsSchemaSixteen ? 16:updated.needsSchemaFifteen ? 15:updated.needsSchemaFourteen ? 14:updated.needsSchemaThirteen ? 13:updated.needsSchemaTwelve ? 12:updated.needsSchemaEleven ? 11:updated.needsSchemaTen ? 10:updated.needsSchemaNine ? 9:updated.needsSchemaEight ? 8:updated.needsSchemaSeven ? 7:updated.needsSchemaSix ? 6:updated.needsSchemaFive ? 5:4}
        // The same check Save makes, before anything is recorded.
        do { try updated.validate() } catch {
            state.status = "\(action) can't be done: \(error.localizedDescription) Nothing was changed."
            return false
        }
        if run != nil && run == lastRun && undoManager?.canUndo == true {
            if !isDocumentEdited { updateChangeCount(.changeDone) }   // saved during the run: it's edited again
        } else {
            undoManager?.registerUndo(withTarget: self) { doc in doc.replace(previous, action: action) }
            undoManager?.setActionName(action)
        }
        lastRun = run
        state.design = updated; state.revision += 1
        // The design's first object (the first stitch laid, however it was added): the Sewing order panel comes to the
        // front, opening if it was closed, so the objects can be followed from the start. Opening a file doesn't count.
        if previous.objects.isEmpty && !updated.objects.isEmpty { Preferences.shared.updatePanels { $0.show(.sewingOrder) } }
        if !lost.isEmpty { state.status = "\(lost.joined(separator: ", ")): stitches edited by hand were replaced by fresh ones, because the shape or settings changed. Undo (⌘Z) brings them back." }
        if let problem = guideProblems.first { state.status = problem }
        state.selection.formIntersection(Set(updated.objects.map(\.id)))
        state.selection.formUnion(updated.objects.filter { $0.lettering.map { selectedLettering.contains($0.id) } ?? false }.map(\.id))
        state.selection.formUnion(updated.objects.filter { ($0.repeatCopy?.id ?? $0.lineRepeat?.id).map(selectedRepeats.contains) ?? false }.map(\.id))
        // A picked point this change took away (Undo of an added point, say) is forgotten, so Delete can't reach for it.
        if state.selectedPathNode == nil { state.selectedNode = nil }
        regenerate()
        return true
    }
    func regenerate() {
        generation?.cancel()
        let snapshot = state.design, revision = state.revision
        let recoveringFromError = state.generationError != nil
        state.busy = true; state.generationError = nil
        // If one object can't be sewn, the rest still get fresh stitches to show (BrokenObjects.swift), and the error
        // stays up so nothing can be exported until it's fixed.
        let task = Task.detached(priority: .userInitiated) { () throws -> (plan: StitchPlan, broken: Set<UUID>, error: String?) in
            do { return (try RunningEngine.compile(snapshot), [], nil) }
            catch is CancellationError { throw CancellationError() }
            catch {
                guard let shown = try? StitchEngine.compileSkippingBroken(snapshot), !shown.broken.isEmpty else { throw error }
                return (shown.plan, Set(shown.broken.keys), error.localizedDescription)
            }
        }
        generation = task
        Task { [weak self] in
            do {
                let result = try await task.value
                guard let self, self.state.revision == revision, !task.isCancelled else { return }
                self.state.plan = result.plan; self.state.brokenObjects = result.broken; self.state.busy = false
                if let error = result.error { self.state.generationError = error; return }   // not marked compiled: it's only a preview
                self.state.compiledRevision = revision
                if recoveringFromError {self.state.status = "Updated stitches ready."}
            } catch is CancellationError { }
            catch {
                guard let self, self.state.revision == revision else { return }
                self.state.generationError = error.localizedDescription; self.state.brokenObjects = []; self.state.busy = false
            }
        }
    }
    /// The largest design.json a project may have. Opening refuses bigger ones, so saving never writes one.
    nonisolated static let largestDesignData = 100_000_000
    /// `snapshot` as design.json. The finished stitches saved with it (there so a project shows them as soon as it
    /// opens) are left out when they'd make it `limit` bytes or more, if `canDropPlan` (not for a project from an
    /// older engine, whose saved stitches are its preview); opening then works them out again. Throws, saying so,
    /// if it's still too big.
    nonisolated static func designData(_ snapshot: Design, canDropPlan: Bool, limit: Int = largestDesignData) throws -> Data {
        let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        var snapshot = snapshot, data = try encoder.encode(snapshot)
        if data.count >= limit, canDropPlan, snapshot.cachedPlan != nil { snapshot.cachedPlan = nil; data = try encoder.encode(snapshot) }
        guard data.count < limit else {
            throw DesignError.invalid("This design is too large to save: its data would pass \((limit / 1_000_000).formatted()) MB. Split it into two designs, or simplify its biggest shapes.")
        }
        return data
    }
    override func fileWrapper(ofType typeName: String) throws -> FileWrapper {
        var snapshot = state.design
        try snapshot.validate()
        if !state.hasVersionMismatch { snapshot.cachedPlan = state.compiledRevision == state.revision ? state.plan : nil }
        var children: [String: FileWrapper] = [:]
        if !state.draft.isEmpty {
            children["draft.json"] = FileWrapper(regularFileWithContents: try JSONEncoder().encode(DraftSnapshot(nodes: state.draft, color: state.currentColor,tool:state.tool == .zoomBox ? state.toolBeforeZoom : state.tool,holeTarget:state.holeTarget,continues:state.continuing?.id ?? state.drawingInto?.id,fromStart:state.continuing?.fromStart,leading:state.drawingInto?.leading)))
        }
        if let image = snapshot.artwork?.data, !image.isEmpty {
            children["artwork.bin"] = FileWrapper(regularFileWithContents: image)
            snapshot.artwork?.data = Data()
        }
        children["design.json"] = FileWrapper(regularFileWithContents: try Self.designData(snapshot, canDropPlan: !state.hasVersionMismatch))
        // A picture of the design, which OpenHoop's Quick Look extension (Thumbnail/) hands Finder as the file's icon.
        if let thumbnail = StitchThumbnail.png(of: snapshot.objects) {
            children["QuickLook"] = FileWrapper(directoryWithFileWrappers: ["Thumbnail.png": FileWrapper(regularFileWithContents: thumbnail)])
        }
        return FileWrapper(directoryWithFileWrappers: children)
    }
    override func read(from fileWrapper: FileWrapper, ofType typeName: String) throws {
        guard let bytes = fileWrapper.fileWrappers?["design.json"]?.regularFileContents, bytes.count < Self.largestDesignData else { throw DesignError.invalid("The project is missing its design data or is too large.") }
        var design = try JSONDecoder().decode(Design.self, from: bytes)
        design.measureSpacingAcrossTwoRows()   // older files: tatami row spacing is now measured across two rows
        design.splitEdgeAndSparse()   // older files: each underlay now has its own settings
        if design.artwork != nil {
            guard let image = fileWrapper.fileWrappers?["artwork.bin"]?.regularFileContents else { throw DesignError.invalid("The project is missing its reference artwork.") }
            design.artwork?.data = image
        }
        try design.validate()
        var draft: DraftSnapshot?
        if let bytes = fileWrapper.fileWrappers?["draft.json"]?.regularFileContents {
            guard bytes.count <= 10_000_000 else { throw DesignError.invalid("The unfinished path is too large.") }
            draft = try JSONDecoder().decode(DraftSnapshot.self, from: bytes)
            guard draft!.nodes.count <= 100_000, draft!.nodes.allSatisfy({ $0.point.finite && abs($0.point.x) <= 10_000 && abs($0.point.y) <= 10_000 }) else { throw DesignError.invalid("The unfinished path contains invalid geometry.") }
        }
        // Concurrent document reads are disabled above, so AppKit invokes this on the main thread.
        MainActor.assumeIsolated {
            restoring = true
            defer { restoring = false }
            generation?.cancel()
            state.busy = false; state.generationError = nil; state.compiledRevision = -1
            state.selection = [];state.selectedNode=nil;state.holeTarget=nil; state.playing = false; state.playback = 1
            state.design = design
            state.plan = design.cachedPlan ?? StitchPlan()
            state.draft = draft?.nodes ?? []
            if let draft { state.currentColor = draft.color; state.tool = draft.tool ?? .run;state.holeTarget=draft.holeTarget
                if let id = draft.continues, design.objects.contains(where: { $0.id == id }) {
                    if let leading = draft.leading { state.drawingInto = (id, leading) } else { state.continuing = (id, draft.fromStart ?? false) }
                }
                state.status = "Unfinished path restored. Continue drawing, or press Enter to finish." }
            state.revision += 1
            if !windowControllers.isEmpty && !state.hasVersionMismatch { regenerate() }
        }
    }
}
