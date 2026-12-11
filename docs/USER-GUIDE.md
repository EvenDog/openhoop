# OpenHoop user guide

How to digitize with OpenHoop, from artwork to a file your embroidery machine can sew. In the app, **Help › OpenHoop User Guide** (**⌘?**) opens this page. For an overview, see the [README](../README.md).

**Contents:** [Getting started](#getting-started) · [Bringing in artwork](#bringing-in-artwork) · [Drawing stitches](#drawing-stitches) · [Editing shapes](#editing-shapes) · [Viewing and measuring](#viewing-and-measuring) · [Lettering](#lettering) · [Patches: borders and appliqué](#patches-borders-and-appliqué) · [Threads and fabric](#threads-and-fabric) · [Hoops](#hoops) · [Checking and saving for the machine](#checking-and-saving-for-the-machine) · [Importing machine files](#importing-machine-files) · [Making it yours](#making-it-yours) · [Keyboard shortcuts](#keyboard-shortcuts) · [When something sews wrong](#when-something-sews-wrong) · [Known limits](#known-limits)

## Getting started

**Install:** download OpenHoop from [openhoop.app](https://openhoop.app), open the downloaded file and drag **OpenHoop** onto **Applications**, then open it from there. It's signed and notarized by Apple, so it opens like any other app, and it updates itself (see [Updates](#making-it-yours)). Nothing else needs installing.

The first time it opens, OpenHoop asks **which machine you sew on**: the brand, the hoop new designs should start in, and whether the machine cuts the thread between parts by itself. New designs then start in that hoop, exports start in your machine's format, and if it doesn't cut threads, exporting reminds you about [Stop at Jumps](#stop-at-jumps). **Open the Sample Design** finishes by opening a small design to look around in; **Start Blank** leaves an empty one. **Help › Set Up Your Machine…** asks again any time. (The sample is also under **File → Open Sample Design**, beside **File → Open Satin + Fill Sampler**.)

### Your first sew-out

1. **Check the hoop:** with nothing selected, Properties shows the design. **Sewing area** shows the hoop it's in, the one you picked when OpenHoop first opened; choose another there for this design (for example **Brother · 4 × 4 in**). [More about hoops](#hoops).
2. **Pick the fabric:** **Fabric type** just above it. **Woven** (quilting cotton, a shirt) is the easiest to start on.
3. **Make something:** open the sample design (**File → Open Sample Design**), type a word (press **A**, click in the hoop, type), or draw a shape from the **Shape** group.
4. **Look before you sew:** press **T** for [Thread View](#checking-and-saving-for-the-machine) and **Space** to watch the stitch player sew it. **⌥⇧R** reviews the sewing order and points out long moves.
5. **No thread cutter?** Many home machines (such as the Brother SE600) can't cut the thread between parts, so the thread is left lying across the fabric. Click **Stop at Jumps** in the **Threads** panel: the machine then pauses after each jump so you can snip it. [Details](#stop-at-jumps).
6. **Save the machine file:** **File → Export Machine File…** (**⌘E**). The format starts as your machine's (see the table below). Save it to a USB stick, or however your machine takes designs.
7. **Sew it on scrap first:** hoop the same kind of fabric with the stabilizer **Fabric type** suggests, drum-tight, and sew. Compare it with Thread View. If something looks off, see [When something sews wrong](#when-something-sews-wrong).

**Which format for my machine?**

| Machine | Format |
| --- | --- |
| Brother, Baby Lock | **PES 6** (the default). If an older machine doesn't list the file, try **PES 1** |
| Janome, Elna | **JEF** |
| Husqvarna Viking, Pfaff | **VP3** |
| Commercial and multi-needle machines | **DST** (stores no colors: print the thread list or worksheet) |
| Melco and others that ask for EXP | **EXP** |
| Singer (older models) | **XXX** |

Your machine's manual lists the formats it reads; if in doubt, it's the one its own designs come in.

> OpenHoop runs on Apple Silicon and Intel Macs with macOS 14 or later, and its designs have been sewn on a Brother SE600. Every machine, fabric and stabilizer behaves a little differently, so test-sew a new design on scrap fabric first.

**The window:**
- **Tool strip** (under the toolbar): every tool as its own button on a walnut band, two rows across the top, in groups (*Pick & shape*, *Stitch*, *Shape*, *Add*, *View*, *Show*, *Zoom*). Rest the pointer on one for its name and key. Tools that can't be used yet are dimmed. **Settings › Tools & player › Tools** moves them to a rail down the left side instead. To rearrange the band, choose **View › Customize Tools…** or right-click it: drag tools into a new order or into another group, drag a group by its name to move it, and drag tools you never use into **Hidden** (they stay in the menus and keep their keys). The band changes as you go; **Cancel** puts it back, and **Reset to Default** restores the usual layout.
- **Precision bar** (under the tools): the selection's exact position, size, rotation and skew, the arrow keys' nudge distance, and one-click arrange buttons.
- **Canvas:** the hoop with your design. Scroll to pan, pinch or Option-scroll to zoom, **⌥0** to fit the hoop. More ways to look: [Viewing and measuring](#viewing-and-measuring).
- **Panels:** Sewing order, Properties, Design (fabric and hoop), Reference image and Threads. When a design gets its first object, **Sewing order** comes to the front (opening if it was closed), so you can follow the objects from the first stitch. With an object selected, **Properties** shows a picture of its stitches at the top, with its name, thread and stitch count on it (a fill also has its style menu there, and an angle dial: drag it to turn the rows, or type the angle under it). Below the picture, tabs split its settings into short pages: **Fill** (or Satin, Line, Lettering), **Underlay**, **Finish** (with start and end points) and **Object** (lock, hide, rename). Numbers sit two to a row, each with its name above it and its unit after it. Under a shape's settings, **Add to this shape** has a tile for each thing you can add to it: a satin **Border**, **Outlines** and offsets, **Appliqué** and a color **Blend**. The tab you pick stays picked as you select other objects. The stitch player sits at the right end of the tool strip.
- **Status bar:** messages, and a **Ready to save** check that turns orange with a short reason when something needs fixing before export.

**Not sure what something does?** Rest the pointer on any tool, button or setting: a tooltip says what it does, with its key.

**Escape** means "done": it returns to the Select tool, stops the stitch player and shows the whole design. While drawing, Escape cancels the path instead.

## Bringing in artwork

**Trace over an image.** **⌘I** imports a PNG or JPEG as a reference image (it never sews). Set its size in the Reference image panel, and drag the **Opacity** slider there to fade it (the image changes as you drag; letting go is one step to undo). Press **⌥D** (or **Move & size on canvas**) to move it or resize it from a corner (Shift stretches it); press Escape when done. As with objects, drag from just outside a corner to rotate it, and click the image (without dragging) for diamonds on its sides: drag one to skew it along that side (Shift turns or leans in steps of 15°); click it again to hide them. The panel also has **Rotate** and **Skew** (type an angle and press Return), buttons that turn it 90° or flip it left to right or top to bottom, and **Straighten**, which takes every turn, flip and skew away. To use just part of the image, click **Crop** and drag a box over the part to keep (Esc cancels): the rest is hidden, not thrown away, and **Uncrop** brings it back where it was. Auto-digitize traces the image as it shows, turned, cropped or not. With no image yet, **Move & Size Artwork** shows a + on its icon and asks for one first, then lets you place it. **D** shows or hides it.

**Put the image between layers.** The reference image has its own row in the Sewing order, at the top to begin with (under everything). Its **▲ ▼** arrows move it one step at a time: the steps listed above it are drawn under the image and the ones below it on top. So you can digitize the background, move the image below it, and trace the next layer over it. Grouped objects (such as the letters of a word) count as one step. New objects go at the end of the list, over the image. It only changes what you see: the image is never sewn.

**Import SVG outlines.** **⇧⌘I** imports an SVG as unstitched outlines at its real size. Select an outline and choose **Running Stitch** or **Tatami Fill** in Properties to make it sew. Curves keep their Bézier handles; strokes come in as center lines. The import report lists anything it couldn't use. [What SVG content is supported](#svg-support).

**Auto-digitize.** **⌥M** traces the reference image into fills. Choose how many colors to reduce it to (2–8, counting the background), whether to skip the background, and the smallest part to keep. You'll see your image beside the traced result before anything is added. Colors are matched to the nearest threads in your thread chart. Each part's width picks its stitch: thinner than 1 mm, a triple running stitch down the middle; a curved strip 1–8 mm wide, satin along the strip (turning with it where it tapers); any other part up to 8 mm across, a satin fill; anything wider, a tatami fill with its holes. Fills run along each part's long side, and touching fills get different angles so they read as separate shapes. Each fill reaches 0.8 mm under the parts sewn on top of it, so no fabric shows where colors meet. Colors that are mostly outlines sew last, and within a color the nearest part sews next. Very small text traces poorly; redraw it as lettering.

**Choose the stitches (paint by numbers).** Beside each color in the Auto-Digitize window, a menu picks the stitch for all of that color's parts: **Auto** (each part by its width, as above), **Tatami**, **Satin**, **Line** or **Leave out**. The preview updates as you pick. To change single parts, click **Fine-tune on Canvas…**: every traced part shows on the canvas over your picture, tinted by the stitch it will get (blue for tatami, orange for satin, green for a line, a dashed outline for parts left out). In Properties, pick a stitch, then click parts (or drag across several) to give them that stitch; parts you change get a bolder edge. A line runs down the middle of a part up to 3 mm wide, or round the edge of a wider one. **Reset** puts back the stitches you picked in the window. **Add Stitches** (or Return) adds them all as one step you can undo; **Esc** adds nothing.

## Drawing stitches

All drawing tools work the same way: **click** for a corner, **press and drag** to pull out a curve, **secondary-click** for an automatic smooth point. Hold **⌘** (or **⌃ Control**) for straight lines: a dashed line from the last point shows where the next click goes, turned to the nearest 15° step (0°, 15°, 30°… straight across, 45°, straight up), and a click with the key held puts a corner there. **Return** finishes, **Escape** cancels, **Delete** removes the last point. Once a shape is finished, the tool stays on with the new shape selected (ready to adjust in Properties), so you can draw the next one straight away; press **Escape** or pick another tool when you're done. Clicking an end of the line or satin you just drew carries it on rather than starting a new one. Projects remember an unfinished path, so you can carry on after reopening.

### Running stitch (⇧N)

A line of stitches along your path. Set **Stitch length** in Properties.

**Bean stitch:** set **Passes** to **Bean ×3** or **Bean ×5** for a bold outline. Each stitch is sewn forward, back and forward again. Stitch lengths of 2.5–3.5 mm suit it.

**Line styles:** **Line style** in Properties sews a line as something other than plain running stitch. Like Fill style, it's a button with a picture: click it for the list of styles, each with a picture of its stitches, and point at one to see the selected line sewn that way on the canvas (nothing changes until you click):

| Style | What it looks like | Settings |
|---|---|---|
| **Zigzag** | The needle swings side to side along the line: a decorative edge, or a light tack-down | **Width** (2 mm), **Spacing** along the line (1.5 mm). Together they set each stitch, so zigzag has no Stitch length |
| **Blanket** | Running stitch with short prongs at regular spacing, like hand blanket stitch: the classic appliqué edge. On a closed shape the prongs point inward | **Prong length** (2.5 mm), **Prong spacing** (3 mm) |
| **Back stitch** | Each stitch goes forward two lengths and back one: a solid, hand-sewn line | **Stitch length** |
| **Stem stitch** | Like back stitch, with each stitch slanting across the line: a twisted rope | **Width** (1 mm), **Stitch length** |
| **Motif** | A small pattern repeated along the line, joined by short runs: 22 built in, from hearts, leaves, stars and scallops to flowers, tulips, snowflakes, suns, clouds, bows, birds, loops, waves, pine trees and houses (projects using one of the 16 added in this version need this version of OpenHoop or later). Each motif bends with the line | **Motif**, **Motif size** (4 mm), **Gap** (1 mm) |
| **Ripple** | The line sewn again and again, each copy the same shape but smaller, shrinking toward a **Target** dot (with **Edit nodes** or the Start & End tool, drag it on the canvas; **Reset target** puts it back). A closed shape spirals in, in one unbroken line; an open line is sewn there and back, each copy smaller. The target starts in the middle of a closed shape, and to one side of a straight or wavy open line | **Lines** (10, from 2 to 50), **Stitch length** |
| **Chain** | Small loops one after another, each starting inside the last, like hand chain stitch | **Width** (2 mm), **Link length** (3.5 mm) |
| **Feather** | A stem that bends a little from side to side, with an arm reaching forward and out at each bend | **Width** (4 mm), **Spacing** (2.5 mm) |
| **Cross stitch** | A row of little X's: a zigzag out along the line and the opposite zigzag back | **Width** (2.5 mm), **Spacing** (2.5 mm) |
| **Herringbone** | Slanted stitches from side to side, each crossing the last near the edge, like a woven braid | **Width** (3 mm), **Spacing** (3 mm) |
| **Ladder** | Two rails along the line with rungs across, sewn out along one rail and back along the other | **Width** (3 mm), **Spacing** (2.5 mm) |
| **Candlewick** | Little knots (eight tiny stitches round one spot) joined by running stitch, with a knot at each end | **Knot size** (1.2 mm), **Spacing** between knots (5 mm), **Stitch length** |

Chain, Feather, Cross stitch, Herringbone, Ladder and Candlewick are new in this version: projects using one need this version of OpenHoop or later.

Projects using line styles, the stipple, motif, cross stitch, gradient or guided fills, lettering on a line, or raised satin are saved as file version 6, which versions of OpenHoop before these stitches refuse to open rather than sewing them as plain stitches.

**Motifs of your own.** Draw a motif with one or more running lines, select them and choose **Edit › Create Motif…**. Name it and check the two previews, then **Save Motif**: it appears under **My motifs** in every **Motif** menu, for motif lines and motif fills. Several lines are joined into one stroke, in sewing order, by straight runs. Copies join from the drawing's left end to its right end, so draw it the way it should stand on the line. A closed shape, whose ends meet, starts and finishes at its lowest point, with runs in and out along its bottom (like the built-in circle). Each object that uses a motif keeps its own copy, so renaming or deleting one in **Settings › New designs › My motifs** never changes a design, and the design opens the same on another Mac. Designs with a motif of your own are saved as file version 14.

### Satin columns (⇧A)

Smooth, shiny columns for borders, outlines and lettering. Two ways to make one:
- **Edge by edge:** with **⇧A**, click pairs of points, one on each side of the column, all the way along; press Return after at least two pairs.
- **Make it longer later:** select the column, choose **⇧A**, and click one of the two points at either end. Drawing picks up from there: click more pairs and press Return, and they join the same column (Esc leaves it as it was). Running lines work the same way with **⇧N**: click the first or last point.
- **From a center line (⇧I):** draw a running line down the middle, set **Satin width** in Properties (0.8–10 mm), then press **⇧I** (or F6) or **Make satin column**. Gentle turns are rounded just enough for the satin to turn, and sharp corners get **smart corners** (below). Turns too tight for the width are explained and the line is left alone.
- **Smart corners** (satin lines, satin outlines and satin borders; on for new ones): a corner sharper than 75° gets a **mitre**, a sharp point with a seam running from the inside corner out to the tip, each side's stitches square to its own side and overlapping the other by 0.5 mm so no gap shows. A corner sharper than 45° gets a **cap** instead: the sides stop at a line across the corner and the point beyond is sewn as a small piece of its own, its stitches running across the corner (the needle runs out to the point first, hidden under the cap). A cap whose stitches would be longer than 8 mm becomes a mitre. Corners of 75° or more stay rounded, and so does a very sharp corner beside a side too short to hold its seam. Sharp points that couldn't be rounded at all now sew. Untick **Smart corners** in Properties (under **Width**) to round the corners instead; tick it again to bring them back. Designs from older versions keep their rounded corners. Projects with a smart corner are saved as file version 10.

Settings: **Row spacing**, **Compensation** per side (**Pull / side** in Properties: extra width because thread pulls the fabric in), **Compensation % of width** (**+ % of width** in Properties), and **Maximum stitch** (**Max stitch**). The percentage adds a share of each stitch's own width on top, so wide parts of a satin get more: new satins start at 3%, so a 2 mm part gets 0.26 mm per side and a 6 mm part 0.38 mm. It's a starting value to tune after a test sew-out. Two helpers, on for new satins:
- **Short stitches on curves:** on the inside of a curve, every other stitch stops short so the thread doesn't pile up.
- **Split wide satin:** stitches longer than the maximum are split into shorter, staggered ones instead of the column being refused. Maximum stitch can be as long as you like, but stitches over 12 mm get a warning: they can snag, and machine files split them all at the same place.
- **Raised (padded):** lanes of padding stitches are sewn along the column first, so the satin stands up off the fabric for a 3D look. Best on columns 3 mm and wider.

### Fills (F3)

Trace a closed outline and press Return. Settings: **Row spacing**, **Stitch length**, **Angle** and **Expansion**. For tatami, wave and guided fills, Row spacing is measured across two rows (from a row to the next one sewn the same way), as embroidery software usually measures it: the default 0.40 mm lays the rows 0.20 mm apart. Designs saved by earlier versions have these spacings doubled when they open, so they sew exactly as before. **Fill style** sets how the rows are laid:

| Style | What it looks like |
| --- | --- |
| **Tatami** | Straight rows (the default) |
| **Contour** | Rings following the outline inward, sewn as a few long spirals |
| **Radial** | Stitches fanning out from a center point; with **Edit nodes** or the Start & End tool, drag the **Center** dot on the canvas to move it |
| **Wave** | Rows that ripple, with a wave height and length |
| **Stipple** | One wandering line that loops through the whole shape and never crosses itself: the quilting look, or a light background. **Stipple spacing** (4 mm) sets how far apart its passes are; it sews without underlay, in stitches of 2 mm at most so its curves stay round |
| **Motif** | Rows of whole motifs (hearts, leaves, stars…) across the shape at the fill angle, every other row shifted half a motif. **Motif**, **Motif size** (5 mm) and **Gap** (1.5 mm); no underlay |
| **Cross stitch** | X's on a square grid, like hand cross-stitch, in every square entirely inside the shape, so the edge steps. Each diagonal is sewn three times for the weight of floss. **Square size** (3 mm) sets the stitches, so there's no Stitch length; no underlay |
| **Gradient** | Tatami rows that open up across the shape, from **Spacing at start** (0.4 mm, solid) to **Spacing at end** (2.5 mm, sheer), for shading or blending two colors. Turning the angle by 180° swaps the solid and sheer sides |
| **Guided** | Rows that bend to follow a guide line you draw over the shape, always one row spacing apart: for hair, feathers, petals and anything that flows. See **Guided fills** below |
| **Satin** | Smooth satin stitches straight across the shape from edge to edge, at the fill angle (drag the angle line to turn them), each one coming back beside the last: for leaves, petals and small shapes. **Row spacing** is the satin density (try 0.36 mm). With **Auto split** (on), stitches longer than the **Split length** (7 mm) are broken every 5.5 mm measured from the shape's left edge, so the breaks form bands that follow its edge rather than a straight groove. With Auto split off, a shape wider than the split length is refused. No Stitch length |

**Pattern** (tatami only): where each row's needle holes go. The thread lies the same either way, but the lines of holes make a texture in the fill: **Smooth** (the default, even fine diagonals), steeper or shallower diagonals, ribs, zigzags, waves, herringbone, chevrons, blocks, steps, hills, arches, sawtooth, rain, wandering wood grain, or **Scattered** holes with no lines at all. Click the Pattern button for pictures of all 56, and point at one to see it on your shape (it shows best with needle points on, and on the real sew-out). The last 12 are **picture patterns** (Diamonds, Small diamonds, Argyle, Triangles, Hearts, Raindrops, Circles, Dots, Tall ovals, Almonds, Lattice, Kites): lines of holes draw a small shape over and over across the fill. **Shape size** sets how wide each shape is, and the shapes turn with the stitch angle, so set the angle to 0° to stand them upright. Only edges that cross the rows steeply show, which is why the shapes are tall and pointed. Patterns are for straight rows: a tatami with stitch angle lines keeps Smooth. Projects using one of the 18 patterns after **Scattered** in the menu need OpenHoop 0.11.0 or later, and the picture patterns need the version after it.

The **Fill style** button shows a small picture of the current style. Click it for the list of styles, each with a picture of its stitches and a line about it. Point at a style and the selected fill is drawn with it on the canvas, outlined in terracotta while you're only trying it; click to keep it, or move off the list (or press Esc) to go back. Nothing changes in the design, and nothing goes on the Undo list, until you click.

**Holes:** select a fill and press **⌥H** to trace a hole (or use **+** and **−** next to Holes).

**Cut out shapes sewn on top** shows only on fills from older versions that have it on: the fill skips whatever is sewn on top of it now, and fills back in if those shapes move. Untick it to sew the fill in full; use **Remove Overlaps** to cut it once instead.

**Stitch angles (⌃H / ⌃⇧H)** (in the Stitch group, and **Stitch angles · Add…** in Properties): select one tatami or satin fill, choose **Add Stitch Angles**, and click two points across it for each line (hold **⌘** or **⌃** to turn the second one to the nearest 15° step, and the same while dragging an end of a line). Each line reaches across the shape, and lines may not cross inside the fill, nor may three or more of them meet the same part of it, like a line across each point of a star or each arm of a Y: rows only turn from one line to one other, so those can't be joined up (if a line would do either, it isn't added, or a dragged line goes back, and the status line says why; a design that already has such lines shows the fill outlined in red, unsewn, until you move or delete some). Beyond an end line, rows run straight at its angle (and between two parallel lines). Between two lines, every point of the shape's edge has a share: how far it is from the first line as a fraction of its distances to both lines. Each row joins the point on one side of the shape to the point on the other side with the same share, so the rows turn evenly from one line's angle to the other's: across a plain shape they fan out from where the two lines would meet, and round a bend (a U, a Z) they turn the whole way round with it, with no seam at any line. Where the rows crowd together toward the narrow side, pairs of rows stop short in bands along that edge, so the spacing stays even and thread doesn't pile up. On a ring (a fill with a hole), draw three or more lines from the outside edge to the hole's edge, all pointing at the middle of the hole, and the stitches run across the ring all the way round. The fill sews in one sweep from one end of the shape to the other. With an end point, the shape is split along the row through it, like a straight fill: the rest is sewn first, ending on that row, then the piece beyond it from its far end back to the end point, so the run out to the far end is covered by that piece. A shape the lines don't cross one after another (a hole or a notch in the way) is cut along the lines and sewn piece by piece, each next to the last. To adjust a line, select the fill, press **H** (Edit nodes) and drag the line: drag one of its square ends to swing that end, or the middle to slide the whole line; the stitches follow when you let go. While you drag (or draw a new line), its angle shows beside the pointer, counted like the fill's Angle. To delete one line, click it (it turns orange) and press **Delete**; this works with Edit nodes or either angle tool, and deletes just the line, not the fill. **Remove Stitch Angles** takes away each line you click; **Remove all** in Properties brings back straight rows. The lines show while the fill is selected with Edit nodes or either tool. On a satin fill the same rows are sewn as a turning satin: each row is one stitch from edge to edge, at the fill's Spacing, split at its Split length with Auto split on (or refused without it), just as a straight satin fill's are.

**Guided fills.** Draw a line over the fill with the line tool (it can reach past the edges; past its ends, the rows carry straight on). Select the fill and the line (Shift-click), then choose **Digitize → Stitch → Use Line as Fill Guide**.
- The line stops sewing and becomes a dashed guide, grouped with the fill.
- The fill's style becomes **Guided**, and its rows follow the guide.
- Reshape the guide with Edit nodes (**H**) and the rows follow.

Each row is the guide moved sideways by whole row spacings, so the spacing stays even everywhere. Far from a bend, rows on its outside round off and rows on its inside close into a corner, so gentle guides look best. A guide can't cross itself.

If you delete the guide, the fill keeps sewing the last shape it had. **Running Stitch** in the guide's Properties turns it back into a line that sews.

**Hand stitch** (at the bottom of a fill's **Fill** tab in Properties): tick it to make the fill look sewn by hand. The needle holes inside each row move a little at random, along the row and across it, so the stitches tilt and cross and the holes no longer line up in tidy diagonals. The ends of the rows stay where they are, so the outline stays crisp, and the underlay isn't changed. **Strength** sets how far the holes move (**Light**, **Medium** or **Strong**), and **Variant** tries another random version of the same settings. A design with it is saved as file version 22, which older versions of OpenHoop won't open.

### Shapes and the stitch picker

Pick a stitch first, then draw. The **Shape** group in the tool strip holds them. Picking one shows the **Next shape** in the **Properties** panel, even while something is selected (select something again to see its properties): its shape and stitches, with a small drawing of it. For a closed shape, the **Sew** buttons pick **Fill**, **Outline** (just the outline) or **Both**. Its **Stitch**, **Fill** and **Outline** buttons open lists with a picture of each choice's stitches, in the thread the shape will get. Picking a closed-shape tool always starts it at a **Tatami** fill with no outline; a change you make then lasts until you pick a tool again. The open-shape stitch is remembered. Picking a shape tool opens Properties if it's closed.

| Tool | How to draw | Stitch it gets |
| --- | --- | --- |
| **Digitize Open Shape (⌥O)** | Click corners, drag or secondary-click for curves, Return to finish | Running, Bean (triple run), Satin line (as wide as **Width** in the bar), or a line style: Zigzag, Blanket, Back stitch, Stem stitch, Motif, Chain, Feather, Cross stitch, Herringbone, Ladder or Candlewick |
| **Digitize Closed Shape (⌥S)** | The same, and the outline closes itself | **Sew** a fill, an outline or both: a **Fill** (Tatami, Contour, Radial, Wave or Stipple) and an **Outline** (Running, Bean, Satin line or any of the line styles above) |
| **Freehand Open Shape (⌥⇧O)** | Press and drag; the line follows the pointer and is smoothed when you let go | The Open Shape stitch |
| **Freehand Closed Shape (⌥⇧S)** | The same, and the outline closes itself when you let go | The Closed Shape stitches |
| **Rectangle (⌥R)** | Click one corner, let go, then click the opposite one (the shape follows the pointer in between), or drag corner to corner; set **Corners** for rounded ones | The Closed Shape stitch |
| **Ellipse (⌥J)** | Click the center, then click again, or drag out from the center | The Closed Shape stitch |
| **Basic Shapes (⌥B)** | Click one of 55 shape pictures in five groups (Geometric, Badges & labels, Nature, Objects, Frames), then click twice or drag, as with Rectangle. Polygon has 3–12 sides, Star 4–12 points, shallow to deep. Frames (ring, square, rounded, scalloped) leave the middle open; **Band** sets how wide they are (1–20 mm), and an outline goes round both edges. Turn on **Open middle** to make any other shape a frame too: its middle is cut out the Band width in from the edge all round | The Closed Shape stitch |

With both a fill and an outline, the shape becomes two objects, grouped so they move together: the fill, then the outline sewn on top of its edge (a satin outline is centered on the edge, like a satin border). When you pick a shape tool, the status line says what the next shape will get.

While dragging a shape, hold **⌘** to keep it even (a square, circle or regular star) and **⇧** to draw it out from where you started. A shape is a normal outline: reshape it with **H**, and change its stitch in Properties.

### Line art

**Add Line Art…** (in the Add group, next to Monogram) adds a ready-made drawing in running stitch: a **Heart divider**, **Scroll divider**, **Laurel branch**, **Oval frame**, **Flower**, **Tulip**, **Butterfly**, **Heart with swirl**, **Snowflake**, **Sun**, **Teacup**, **Anchor** or **Rosette**. Click one in the picture grid, set its **Width** (20–200 mm, 60 to start) and its **Stitch**: **Running**, or **Bean (triple)** for a bolder line. It's added in the middle of the hoop in the current thread, as one group: move or resize it like any group, or ungroup it to change a part.

Lines that touch are joined into one continuous line, going back over a line already sewn where it has to (as hand double running does), so most drawings sew in one go with no trims. With **Bean**, those stretches sewn a second time are sewn once, not three times (like **Sew retraced parts once** on a redwork line), so they come out about as bold as the rest. Parts that float free, like the butterfly's spots or the sun's face, are separate lines, with a jump to each; the dialog says how many.

### Underlay and finishing

**Underlay** is a quick first layer that holds the fabric still. Satins and fills have two layers, **Underlay 1** and **Underlay 2**, each a section of the **Underlay** tab in Properties with its own type and settings. Underlay 2 sews after Underlay 1, and both sew before the top stitches. **U** turns underlay on or off; **⇧U** shows or hides it on the canvas; to see an object's underlay without the stitching on top, right-click the Underlay button and pick **Only underlay** (see Viewing below).

- **Satins:** **Auto** (the default for new satins, borders and appliqué edges), center run, edge run, zigzag or double zigzag (a zigzag down the column and back, crossing itself in X's, for wide satins; it comes back to where it started by itself). Auto picks both layers from the satin's average width each time it sews, so it follows reshaping: a center run under 2 mm, an edge run up to 4 mm, and an edge run then a zigzag above that (from 2 mm on knit and towel). These steps are starting values to tune after a sew-out. With a chosen (not Auto) Underlay 1, Underlay 2 sews back along the column, so the top stitches start where it ends. Common pairs are center run then zigzag, or edge run then zigzag (or double zigzag) for wide satins.
- **Fills:** edge run, tatami (sparse rows across the shape), double tatami (tatami rows, then the same rows turned 90°, so they cross) or zigzag (one stitch from edge to edge across the shape, then back, stepping along by the spacing; swings over 7 mm are split so they can't snag). New fills sew an edge run, then tatami rows. Tatami can be both layers (crossed tatami): Underlay 2 starts square to Underlay 1, for firm support under big fills or on stretchy fabric. Double tatami gives the same crossing in one layer, so it can follow an edge run.

Each layer shows only the settings its type uses: **Inset** (how far inside the edge it runs) for edge runs, zigzags, double zigzags and tatami; **Spacing** for zigzags, double zigzags and tatami rows; **Length** (stitch length) for center runs, edge runs and tatami; and **Angle** for tatami and a fill's zigzag. A fill underlay's angle is measured from the fill's angle, so 90° runs straight across the top rows and turning the fill turns the underlay too. For contour, radial and guided fills (and tatami or satin steered by stitch angle lines), whose own rows don't follow an angle, it's the rows' direction itself. Auto uses Underlay 1's inset and spacing. A new Underlay 2 starts with Underlay 1's numbers, then keeps its own. Turning underlay off (or picking the same type for Underlay 1, except tatami on fills) clears Underlay 2. Files from older versions open sewing exactly as before (a fill's Edge + sparse becomes an edge run, then tatami).

**Finishing:** in **Finish**, **Then** says how the needle gets to the next part: **Jump** (the frame moves without sewing) or **Run** (running stitches straight to the next part, which sews over them: no trim and no ties, so no thread left lying across the fabric, handy on machines without a thread cutter). A run only sews when the next part is the same thread and nothing stops in between; otherwise it jumps, and runs of 15 mm or more get a warning, since they may show. **Trim** cuts the thread before the next part, the **Tie in** and **Tie off** chips under **Ties** add tiny locking stitches (a lit chip ties; click one to choose **Off**, **Always** or **When far**, shown as "· far"), and **Stop after** pauses the machine. Trim is **When far** to begin with: the thread is cut only when the next part in the same thread starts at least 3 mm away. Closer than that, one plain stitch carries the thread across, with no tie-off or tie-in. Choose **Always** to cut however close the next part is, or **Off** to never cut. A color change or a stop always cuts. Tie in and Tie off are **Always** to begin with; **When far** ties only after (or before) a move of at least the tie distance (1 mm), or where the thread is cut.

**Connectors** (the design's Properties, with nothing selected) set the distances "When far" means: **Trim distance** for trims (3 mm) and **Tie distance** for ties (1 mm). They also set the **Tie stitches** (how many locking stitches, and how long: 1 × 0.6 mm to begin with) and the **Run connector stitch** length (2 mm).

**Start & end points (⌥E):** select an object, press **⌥E**, click where it should start; Option-click where it should end. With **Edit nodes** or the Start & End tool, a selected object shows where it starts as a green crosshair (+) and where it ends as a red one turned to a cross (×). Drag either one to move it; each drag is one step to undo. Each object has its own points: with a group selected (such as a laydown's parts), click on the part you mean, even one lying under other objects. Lettering is one object: it sews its letters in order, so a click anywhere sets the word's start on its first letter (Option-click: its end, on its last letter), and the points are kept when you change the text, font or size. The first stitch goes exactly on the start point and the last exactly on the end point; a point off the shape moves to the nearest place just inside it. Fills run inside the shape from the start point to where they begin, hidden under the stitching, and are sewn toward the end point so the last row finishes right beside it. Lines and satins sew from whichever end is nearer the start point; with only an end point set, they finish at the end nearer it (closed outlines start and finish beside it). A line or satin can start part way along. Click on the line, or on the satin: the needle starts there and runs to the nearer end, then sews the whole thing from that end. On a satin the run goes along the middle of the column, hidden under the satin; on a line it goes back through the line's own needle holes, so that stretch is sewn twice. (A start point more than 1 mm off a line just picks the nearer end.) A satin can also end part way along: it's then sewn in two halves that meet at the end point (the needle runs hidden through the unsewn half between them), so a faint join may show there on shiny thread. A line can end part way along too: after the line, the needle comes back along it through its own holes to the end point. Closed outlines and satin borders start right beside their start point and finish at their end point: an outline carries on round, the shorter way, to the end point; a border is sewn the long way round to the end point, then the needle runs hidden back through the rest and sews it to finish there. An end point within 1 mm of an end just finishes at that end, and the End marker shows there. **Auto for all** starts each object where the previous one ends, to cut down on travel.

## Editing shapes

- **Select (O):** click to select, Shift-, Control- or ⌘-click to add more (or take a selected one out), drag to move. Drag from an empty spot to draw a box: everything wholly inside it is selected (hold **⇧**, **⌃** or **⌘** to add to what's already selected). In the sewing order list, Shift-click selects everything between the last object you clicked and this one, and Control- or ⌘-click adds or removes one; right-click a row (two-finger click on a trackpad) for its menu. Drag a row (or the selection) up or down the list to change when it sews: a line shows where it will go, and dropping below the last row sends it to the end. Groups and lettering move whole and are never split. **Sequence by Color** (the palette button under the list, or **Edit › Sequence by Color**) gathers each thread's objects together so the machine changes thread as few times as possible. Arrow keys nudge the selection (1 mm; change it in the precision bar's **Nudge**); with nothing selected they step the stitch player instead. Small squares round the selection resize it: drag a corner to keep its proportions (hold **⇧** to stretch freely) or a side to stretch it one way; the opposite side stays put. Just outside a corner the pointer becomes a curved arrow: drag there to rotate the selection around its middle (a small cross marks it while you turn). Click the selection again and the handles on its sides become diamonds: drag one to skew it, the top or bottom sideways and the left or right side up and down, while the opposite side stays put (the corners still resize). Hold **⇧** to turn or lean in steps of 15°. Click it once more, or select something else, for the stretch handles. A selected object also shows where it starts sewing (a ring) and where it ends (squares inside squares), in every tool; drag either with Select to set that point. Points you set are labelled Start and End.
- **Edit nodes (H):** drag points and their curve handles. Click a selected object's edge to add a corner point there (keep holding to drag it into place), or secondary-click the edge to add a curve point: the edge stays as it is until you drag the point, then bends smoothly through it. On a satin, either adds a new rung. A drag that would leave the shape unable to sew (such as a satin rung crossing a rail, or a fill's edge crossing itself) goes back, and the status line says why. While you drag, the shape turns red and the status line warns you before you let go. To switch a point between a sharp corner and a smooth curve, click it and use the **Corner | Smooth** switch that appears above the canvas, press **Space**, secondary-click it, or choose **Digitize › Pick & Shape › Corner / Smooth Point**; Option-drag moves one handle on its own. **⌥⇧I** inserts a point under the pointer; **Delete** (or **⇧⌫**) deletes the selected one; with no point selected, Delete removes the whole object. On a tatami or wave fill, a line across the shape shows its stitch angle: drag either square end to turn the stitches: the other end stays put and the line runs from it to the pointer, as long as you drag it (the angle shows beside the pointer, rounded to whole degrees; hold **⌘**, **⌃** or **⇧** for 15° steps), and the stitches follow when you let go. Drag the line itself to move it anywhere handy: moving it never changes the stitches. Double-click the line to put it back across the whole shape, through the middle.
- **Stitch errors:** if an object can't be sewn, it's outlined in red and the status bar says why. Everything else keeps showing up-to-date stitches, but export waits until the error is fixed.
- **Arrange:** mirror, rotate, resize, duplicate (**⌘D**), sew earlier or later, hide and lock (**K**). Hidden objects still sew; hiding only declutters the canvas.
- **Wreath / Kaleidoscope (⌥⇧W)** (in the Add group, or **Digitize › Add**): select what to repeat (a leaf, a flower, a word), press **⌥⇧W** and click the center. Dashed outlines show the copies going all the way round it, each turned a further step; click again to move the center. In Properties, set **Copies** (2–100, counting the selection itself) and tick **Mirror every other** for a kaleidoscope, where every other copy is a mirror image so neighbours face each other in pairs (the count then stays even). **Apply** (or Return) makes it as one step to undo; Esc leaves it unmade. Fill rows turn (and mirror) with each copy. The selection and its copies become one group, sewn one thread color at a time all the way round the circle: a green leaf under a red flower sews every leaf, then every flower, so the wreath changes thread no more often than the selection did, and what lay on top still does. Copied lettering stays editable, each copy on its own.
- **Copies Along Line** (in the Add group, or **Digitize › Add**): draw an open line with the line tool, select what to repeat and the line (Shift-click), and choose **Copies Along Line**. Copies are set out evenly from one end of the line to the other, and the line becomes a dashed guide that doesn't sew. In Properties, set **Copies** (1–200), or drag **Spacing** (2–50 mm) to set them closer or further apart: the line fills with as many copies as fit, still from end to end, and keeps filling as you reshape it (typing Copies again goes back to that number). Then **Turn with line** (each copy follows the line's direction; off, they all stay upright), **Sit** (Center on the line, Above or Below it, or Alternate sides; above is on the left looking along the line the way it was drawn) and **Mirror every other** (flipped over the line, like leaves on both sides of a stem). Reshape the line with Edit Nodes and the copies follow. Reshaping it or changing a setting builds them again from the first copy, so change that one's color, stitches or size and the rest follow; changes to the others are replaced. Like a wreath, they sew one thread color at a time. Deleting the line, or **Break apart** in Properties, leaves the copies as ordinary objects.
- **Scatter** (in the Add group, or **Digitize › Add**): draw a closed shape to scatter in (a circle, a heart, any fill or closed outline), select it and what to scatter (Shift-click), and choose **Scatter**. Dashed outlines show copies dropped at random inside the shape. In Properties, set **Copies** (1–300), the **Smallest** and **Largest** size (as a share of the original), the **Gap** between copies and from the shape's edge, and **Turn at random**; **Shuffle** tries another random layout with the same settings. If fewer fit than you asked for, Properties says how many. **Apply** (or Return) makes it as one step to undo; Esc leaves it unmade. The shape only marks the area, so it's used up, and the copies replace the originals. They're grouped and sew one thread color at a time, each copy on to the nearest one not yet sewn.
- **Sequence by selection order:** Shift-click objects on the canvas (or ⌘-click them in the sewing order list) in the order they should sew, then choose **Sew in click order** (Properties, with several selected), the numbered-list button in the precision bar, or **Edit → Sequence by Selection Order**. They sew one after another in that order, starting where the earliest of them sewed; everything else keeps its place.
- **Skew:** click the selection a second time with Select and drag a diamond handle on its side (see Select above), or type an angle in **Skew** in the precision bar and press Return to lean the selection sideways, like italics: positive leans the top to the right. Fill rows lean along.
- **Align and space:** with several objects selected, the row of small buttons in Properties lines them up by their left edges, centers or right edges, tops, centers or bottoms, or both centers. They line up with **the object you select last**, which stays put. **Space evenly across / down** (three or more) leaves the outer two in place and makes the gaps between neighbours equal. A group moves as one block, and locked objects stay put. These are in the Edit menu too.
- **Group (⌘G) and Ungroup (⌘U):** groups move, turn, resize and recolor together. Option-click picks one member. Groups can go inside groups: select two or more groups (and any other objects) and Group them, and **Ungroup** takes off one layer at a time, giving the groups inside back. A click selects the outermost group; each Option-click on the same object steps one group further in, down to the object itself. A design with groups inside groups is saved as file version 25, which older versions of OpenHoop won't open.
- **Rename:** double-click an object's name in the sewing order (or right-click it and choose **Rename**), or click its name (with the ✎) at the top of Properties, and type a new one. Return keeps it, Esc keeps the old name, and Undo puts it back. **Edit › Rename Object…** does the same. Until you rename it, an object is called after its stitch and a number, and the name follows the stitch: change Zigzag 2's Line style to Ripple and it becomes Ripple 2. A name you've typed stays as it is. Lettering shows its text instead of a name; change the text in Properties.
- **Lock and hide from the sewing order:** each row has a lock at its right: solid when the object is locked, faint while the pointer is over the row. Click it to lock or unlock. Right-click a row for **Rename**, **Lock / Unlock** and **Hide / Show**. On a group's row or lettering, these act on all its objects. Each is one step to undo.
- **Copy, cut and paste (⌘C, ⌘X, ⌘V):** within a design or into another. Pasted objects go at the end of the sewing order, where they were copied from; pasting again into the same design shifts each copy 3 mm.
- **Convert:** turn a running outline into a fill, or outlines back into running stitch.
- **Edit Stitches (E)** (in the Pick & shape group): select one line, satin or fill and press **E**. Its needle points show as small squares, and the top of the **Properties** panel says you're in Edit Stitches (its **Done** button, or Escape, leaves it). Click one to select it (Shift- or ⌘-click adds more, or drag a box around several), drag to move them, press **Delete** to remove them, and Option-click on a stitch to add a needle point there. Escape when done. The object keeps its settings and Properties says **Stitches edited by hand**. The edits sew until you change its shape or a setting: then fresh stitches replace them and the status bar says so (Undo brings them back). Moving, turning, mirroring, resizing or skewing the object keeps them. **Regenerate** in Properties throws them away on purpose.
- **Knife (⌥K)** (in the Pick & shape group): click points across what to cut and press **Return**. It cuts the selected objects, or everything on show if nothing is selected. Each piece keeps the stitch settings and color: fills and closed outlines split into the areas on either side of the line, satins are cut across the column, and lines are cut where the knife crosses them. Cutting a border once opens the ring. The line has to run right across a shape, from outside to outside. The Knife stays on for the next cut; Escape when done.
- **Branching (I)** (in the Pick & shape group, or **Branch** in Properties with several selected): select two or more fills, satins or lines, press **I**, then click where the branch should start and where it should end (**Return** at either step lets OpenHoop choose). The objects are put in order (each next is the nearest one left), take the first one's thread, are grouped, and each starts where the one before finished. Where they touch or overlap, the needle travels from one to the next inside them instead of trimming, so lines that meet (a tree's branches) or touching shapes sew in one go; where they're apart, it ties off and trims as usual. An object whose stitches you edited by hand keeps them (and its own start and end); the next object starts where those stitches finish. Ungroup to sew them separately again.
- **Weld (⌥W):** select overlapping fills, closed outlines or satins and weld them into one fill (also **Weld** in Properties). It takes the settings of the topmost object (the one sewn last) and its place in the sewing order; if that's a satin or outline, you get a fill in its color. Parts that don't touch become separate fills. Pieces cut with the Knife weld back together.
- **Break Apart** (**Digitize → Pick & Shape**): splits what's selected into parts you can change one by one. Lettering and monograms become plain shapes (still grouped; their text or initials can't be edited after that), copies along a line become ordinary objects, and each hole of a fill gets a new fill of its own, with the same settings and color, right after it in the sewing order. The fill keeps its holes, so nothing is sewn twice, and each new piece can be recolored, moved or deleted.
- **Join Lines** (**Digitize → Pick & Shape**, or **Join lines** in Properties with several selected): select two or more open running lines, or two or more satin columns, and join them end to end into one. Starting from the one sewn first, the nearest free end is joined on next, turning a line round where needed; ends that touch become one point, and a gap is bridged by a straight stretch of line (or the column carries on across it). The joined object keeps the settings, color and place in the sewing order of the one sewn first. Closed shapes, lettering and monograms can't be joined; use Weld for overlapping shapes.
- **Remove Overlaps:** select fills (or nothing, for the whole design) and choose **Remove Overlaps** (Digitize › Pick & Shape, the Pick & shape group, or **Remove overlaps** in Properties with several selected). Each fill that something sewn after it covers has that part cut out of its outline, so it isn't stitched twice, keeping 1 mm under the edge so no gap shows. The cut is made once and stays: move or delete the shape on top later and the fill stays as it was cut (Undo puts it back). A fill cut into separate pieces becomes those pieces, with its settings, grouped; a fill covered completely is removed. Where it was cut, its outline is made of straight corner points; **Smooth Shapes** thins them out.
- **Smooth Shapes (⌥N)** (in the Pick & shape group): removes the nodes that barely shape the selected outlines, each within 0.2 mm, which tidies shapes after Knife, Weld or an SVG import. Satins lose a rung at a time. Press again to remove more; Undo if it went too far.
- **Undo** (⌘Z) and **Redo** (⌘Y or ⇧⌘Z) work on whole edits; each drag is one step.

## Viewing and measuring

**Zoom** (the Zoom group, and the View menu):
- **Zoom box (B):** drag a box around the part to look at and it fills the canvas; a click zooms in 2× around the pointer. Then you're back in the tool you had, even in the middle of drawing a path. Escape cancels.
- **Real size (1):** shows the design at its actual size on your screen, worked out from the size your display reports to macOS, so hold a ruler up to it to judge small text.
- **Zoom to design (0):** fills the view with the whole design.
- **Zoom to selected (⇧0):** frames the selection.
- **Fit hoop (⌥0), zoom in (Z), zoom out (⇧Z).**

**Show** (the Show group, and the View menu) switches parts of the view on and off. These only change what you see: everything still sews. OpenHoop remembers your choices (and the grid), so new and opened designs start the way you left them; only **Hide unselected objects** starts off each time.
- **Stitches (S)** and **Outlines of every object (L)**: hide the stitches and show the outlines to check shapes against the artwork. With Thread View off, each stitch is a fine line, so you can see which way a fill's rows run, and the selected objects' stitches turn blue so they stand out.
- **Connectors (⇧C):** the dashed travel moves between parts. They show in the stitch view and are hidden in Thread View until you switch them.
- **Needle points (.)** and **Underlay (⇧U).** Needle points show as small dots once you zoom in (300% or more), in Thread View too. The Underlay button shows or hides underlay; right-click it (or use **View › Show**) for **Only underlay – all objects** or **Only underlay – selected objects**, which leave out the stitching on top so you can check the underlay itself (the selected-objects view keeps the rest of the design as it is). A dot in the button's top-right corner marks these views. (A short curved line in a tool button's bottom-right corner means it has more choices on right-click.) Only shown or hidden is remembered for next time.
- **Hide unselected objects (⇧S):** keeps only the selection in view, to work on one part of a busy design. Clicking empty canvas shows everything again until you select something else.
- **Rulers & guides (⌘R):** hides the rulers and guide lines for a clear canvas. Your guides are kept and come back with the rulers.

**Review Sewing Order (⌥⇧R)** (the list button in the View group, and the View menu) steps through the design in the order it sews, to check where each object starts and ends before you sew it. **→** goes to the next step and **←** back (**↓ ↑**, **⌘T ⇧T** and the arrows at the top of Properties do too); click an object, or a row in Sewing order, to jump to it. Lettering is one step. The canvas shows everything sewn up to and including the step, with its start (+) and end (×). A dashed line runs from where the step before ended (a faint ×) to this start, labelled with what happens on the way, such as **Trim, then 18.6 mm**, **Jump of 6.0 mm, not trimmed** or **Trim and thread change, then 9.0 mm**. What's still to sew is faded; **Settings → Look → Reviewing the sewing order** can hide it instead, like a sew-out paused at that step. The **Review** section at the top of Properties names the step and repeats the move, and says whether its start and end are automatic or set by you. Drag the + or × to move them, or click **Set…** to use the Start & End tool; the line and its label follow the new stitches. Switch the section from **Step** to **Route** to see the whole route at once: every step's number sits at its start, and an arrow runs from each step's end to the next start (dashed for a trim, dotted for a thread change, a thin line for a jump that isn't trimmed). Numbers that would cover each other move aside, with a short line back to their start. Route also counts the trims and thread changes. Stepping with the arrow keys goes back to Step.

**Warnings:** while reviewing, moves worth a second look are terracotta: on the canvas, in the step's details (with what you could do about it), on the step's row in Sewing order (a small triangle), and in a list under **Route** (click one to look at its step). A move is warned about when the next start is 15 mm or more from where the step before ended in the same thread (time spent travelling, and a long tail to snip), or when a jump isn't trimmed although it's at least the design's **Trim jumps of at least** distance (the thread lies across the fabric). A move where the thread changes is never warned about: the machine stops and starts afresh there anyway. **Esc** (or ⌥⇧R again) finishes the review (after **Set…**, the first Esc goes back to Select), and so does picking a drawing tool or playing the stitch player.

**Measure (M)** (in the View group): drag from one point to another, or click one point and then the other, to read the distance (in mm or inches) and its angle (counted counterclockwise from pointing right, like Rotate). After the first click the line follows the pointer, and Escape drops it. Hold **⌘** or **⌃** to turn the line to the nearest 15° step. The line stays until you measure again or change tools. Snap to grid applies.

**Rulers:** a thin line on each ruler follows the pointer, so you can read where it is at a glance.

**Guides:** drag down from the top ruler for a side-to-side guide line, or right from the left ruler for an up-and-down one; the position shows beside the pointer while you drag. With Select, drag a guide (where no object is under the pointer, the pointer turns ↔ or ↕) to move it, or back onto its ruler to remove it. **View → Clear Guides** removes them all. With **Snap to grid** on, points and drags close to a guide land on it. Guides are saved with the design but never sewn.

**Grid color:** the grid draws light lines on dark cloth and dark lines on light cloth. To pick your own color and strength, open **Settings → Look → Grid lines** and choose **Custom** (the color picker's opacity slider sets how strong the lines are).

## Lettering

Press **A** (or **Add → Text**), then click on the design where the lettering should go. The word appears there in the last font and size you used, selected, and **Lettering** in Properties is ready for you to type over it.

- **Trying fonts:** the **Font** list in Properties shows your own words in every font. Click one, then press **↑** or **↓** to move to the next: the lettering on the hoop changes as you go, at its real size, so you can see what fits. Fonts tried one after another are one step to undo, so **⌘Z** goes back to the font you started with.
- **Embroidery fonts** (recommended): 29 hand-digitized fonts, from 2.8 mm tiny text to 140 mm monograms: block letters and scripts, gothic, brush, storybook, art deco, western and handwriting styles, mostly satin (Sacramarif is a fine running stitch script, Western Light is filled). Each shows the size range it was made for; switching to one keeps the height if the font was made for it, or moves to the nearest size it was. **Font credits…** lists each font's license.
- **System fonts:** any font on your Mac, as fills or outlines, 3–200 mm tall. Below about 10 mm, use an embroidery font instead.
- **Several lines:** up to 10 (Option-Return starts a new line), aligned left, center or right, with adjustable line spacing. Arched lettering sets its lines as rings around one center, like a round badge: each is centered on the arch, one line spacing in from the last for **Arch up** (so it curves more) or out from it for **Arch down**. The radius is the first line's; if the innermost line would be too tight, Properties says what radius it needs.
- **Shape:** **Straight**, **Arch up** or **Arch down**, with the arc's radius, or **On a line** (below).
- **Envelope** (straight lettering): bend the whole word into a shape, and the letters stretch to fill it, like printing it on rubber and pulling the rubber. **Bridge** curves the top and bottom edges (both up for an arch, apart for a bulge, together for a pinch), **Pennant** tapers the word toward one end, **Perspective** slides the box's corners sideways so the letters lean, and **Diamond** bends the top and bottom to a point. Pick one under **Envelope** in Properties; it starts already bent so you see the shape. Properties lists each handle's move in mm, or press **H** (Edit Nodes) and drag the round handles on the dashed outline: hold **Shift** to bend the opposite edge (Perspective: the other end of the edge) the other way, or **⌘** to bend it the same way. The envelope stays with the lettering: change the text, font or size and the new letters are bent the same way, and it grows with the letters. Bending so far that the letters would fold over is refused. **None** takes it off. Arched lettering and lettering on a line keep the envelope but aren't bent by it until they're Straight again. Projects with an envelope are saved as file version 9.
- **Lettering on a line:** draw a line with the line tool, select the lettering and the line (Shift-click), and choose **Digitize → Add → Put Lettering on Line**.
  - Each letter stands on the line, turned to follow it. The word is centered on the line, and past the line's ends it carries straight on.
  - The line stops sewing and becomes a dashed guide, grouped with the word.
  - Reshape the line with **Edit Nodes (H)** and the letters follow.
  - It works with one line of text. Choosing **Straight** or an arch in Properties takes the word off the line; the line stays, unstitched, for you to delete or reuse.
- **One object:** lettering is one step in the sewing order and moves, resizes and recolors as one. Clicking any letter (even Option-clicking) selects the whole word, and Ungroup leaves it whole.
- **Edit it in Properties:** with the lettering selected, **Lettering** in Properties changes the text (the letters update when you pause typing), the font, height, **Letter spacing** (extra space between letters in mm; negative pulls them closer), **Between letters** (Trim when far keeps the font's own trims; **Always trim**, **Jump, no trims**, or **Run**, which sews running stitches the next letter covers) and the **Baseline** (straight or arched, with its radius). With several lines, **Lines** aligns them and **Line spacing** sets the gap. Each change is one step to undo. Double-click lettering (or press **⌥L**) to jump to its text. If you had changed any letters by hand, Properties says that these settings rebuild them.
- **Move one letter:** with **Edit Nodes (H)**, each letter has a small diamond handle below it. Drag it to move just that letter, sideways or up and down. It stays where you put it when you change the text, font, size or spacing (moves are kept by the letter's place in the word: 1st letter, 2nd letter…). **Reset letter positions** in Properties puts them back.
- **Break apart:** **Digitize → Pick & Shape → Break Apart** (or **Break apart** in Properties) turns the lettering into separate shapes, still grouped, so you can reshape each letter's points. Its text can't be edited after that.

### Monograms (⌥⇧M)

**Add Monogram** (in the Add group, next to Text) puts a monogram in the middle of the hoop, in the current thread, with the choices you used last, and selects it. Its choices are in **Properties**, and the monogram on the hoop changes as soon as you pick one. Type one to three **initials**, pick a **font** from the same list as lettering (the embroidery fonts, or Mac fonts such as Didot and Baskerville, converted to fill), the **height** of the tallest initial, and a **layout**:
- **Big middle:** the middle initial (usually the surname) larger, the others smaller on either side.
- **Side by side:** all the same size in a row.
- **Stacked:** one above the other.
- **Diamond:** a tall middle with shorter initials close in on either side, to suit a diamond border.

Add **ornaments** either side (swirls, a flourish or lines in bean stitch; leaves, dots, hearts, stars, diamonds, a laurel sprig or a flower; all drawn for OpenHoop) and a **border** (circle, oval, rounded rectangle, square, diamond, hexagon, octagon, shield or heart) sewn as satin, with its width and the gap to the monogram. Layouts, ornaments and borders are pictures drawn with your own initials and font; point at one to see its name. Each change is one step you can undo (initials typed, or fonts tried, one after another undo together). Drag the monogram to move it. **Double-click** it later (or **Edit Monogram**) to put the cursor back in its initials; it's rebuilt in the same place. Embroidery fonts are only digitized for certain sizes, so an initial that would fall outside them is kept within, and the status bar says so. Ungrouping turns a monogram into plain shapes.

## Patches: borders and appliqué

**Satin border.** Select a fill or closed outline to add a satin column around its outside edge (1 mm or wider, default 3), like the edge of a patch. Sharp corners get smart corners (see **Satin columns**) and the rest are rounded just enough for the satin to turn; shapes too thin for the width are explained. To change a border's width later, select it and type a new **Width** in Properties (satin columns made from a line have it too). The satin is rebuilt around the same middle line; a satin line's sharp turns can't be widened past the width they were made at, and Properties says so.

**Color blend.** Select a fill and choose **Color Blend…** (Add menu, or **Make…** beside Color blend in Properties) to fade it from its own thread into a second one. Pick the first thread (the shape's own to begin with; with several shapes selected you can keep each one's own) and the second from the design's palette or **Thread Chart…**, and the kind of blend: **Straight** runs across the shape in a direction (pick one of eight, or drag across the preview from where the first thread should be solid toward the second; whole degrees, hold Shift for 15° steps); **Wave** does the same on rippling rows (set the ripple's height and length in Properties, on either layer); **Radial** runs along rays from the fill's center out to its edge, each ray changing color part way out; **Contour** runs along rings that follow the outline, from the middle out to the edge; **Guided** (offered when the fill has a guide line, see **Guided fills**) runs on rows that follow the guide, from one side of it to the other. For Radial and Contour, **Direction** picks whether the first thread is in the middle or at the edge; for Guided, which side of the guide it's on (left and right as the guide was drawn). The ⇄ button swaps the colors. The **Mix** bar sets where the colors mix, like Levels in a photo editor: drag the left handle to where the first thread stops being solid, the diamond to where the two are half and half, and the right handle to where the second thread is solid (a new blend runs across the whole shape, half and half in the middle). The two threads' rows are spaced so that together they cover the fabric once all the way across: as one thins out, the other fills in, and past its fade a thread sews nothing. The preview shows the real stitches, as plain lines or, with **Thread View**, as real thread. The fill becomes two fills of the same shape (gradient, wave, radial, contour or guided), grouped: its own thread solid where the blend starts, the second thread on top, solid where it ends, with no underlay of its own. The two layers stay linked: reshape, move or turn either one and the other follows (turned to face the opposite way), so they always cover the same shape. The Mix bar is in Properties too when a blend is selected. Each layer keeps its own spacing: **Spacing at start** is how close its rows are where it's solid (for straight, wave and guided blends measured across two rows, like tatami spacing, so a blend is as dense as a tatami fill), and rows further apart than **Spacing at end** (5 mm) are left out. Blends made before this version were half as dense; they sew as they did until you change them with **Color Blend…**. To change the second thread or the direction later, select the blend and choose **Color Blend…** again (**Edit…** in Properties). Giving either layer another fill style, or deleting one, turns them into two ordinary fills; Undo links them again. On a contour blend, the Mix bar measures by area, so half and half means half the shape each color (most of a shape's area is near its edge); a radial blend measures along each ray. Projects with color blends need OpenHoop 0.9.3 or later, and wave, radial, contour or guided blends this version or later.

**Outlines & offsets (⇧⌘O).** Select fills or closed outlines and choose **Digitize › Add › Outlines & Offsets…** to add new outlines around them: one right on the edge, and up to two **offsets** a set distance away. Offsets go outside the shape; give a distance below 0 to put one inside it, like a contour line. Pick any line stitch (running, bean, satin line, zigzag and the rest), and switch on **Outline holes too** to go round the shape's holes as well. Offsets keep clear of holes, and their corners can be **Sharp** (very narrow points are cut off flat rather than making long spikes) or **Rounded**. The new outlines sew in the current thread, right after their shape, and are ordinary closed outlines: recolor, reshape, reorder or delete them like any object.

**Appliqué (F7 or ⌥Q).** Sews a piece of fabric on instead of filling the shape with stitches. The shape becomes three grouped parts, in its own thread:
1. **Placement line**, then the machine stops: lay your fabric over the line.
2. **Tack-down** (an open zigzag, or a running line) holds the fabric, then it stops: trim the fabric close to the stitching.
3. **Satin edge** (2.5–8 mm) covers the cut edge.

## Threads and fabric

**Holding the fabric** (in the Design panel):
- **Basting box:** long running stitches around the design, sewn before everything else in the design's first thread (so the machine doesn't stop), that hold the fabric to the stabilizer. Pull them out after sewing. Set how far outside the design it runs with **Margin** (5 mm to start). It stays inside the hoop: on a rectangular hoop it's cut back to the edge, and on an oval one the margin shrinks until the corners fit.
- **Laydown (⌥⇧L, or Add laydown…):** a light, open fill under the whole design (or the selection) that flattens the pile of towels, fleece and velvet so stitches don't sink in. The dialog sets how far it reaches past the edge, row spacing (measured across two rows, like tatami: 4 mm lays rows 2 mm apart), stitch length, angle, one layer or two crossed ones, and its thread (one matching the fabric hides best), with a preview. Shapes close together share one laydown, which also covers the gaps between them. It's added as a group that sews before what it lies under; change its spacing or angle in Properties afterwards like any fill.

**Thread colors.** The Threads panel shows a thread library: pick a chart from its menu (the basic colors, a machine palette, a thread brand such as Isacord or Madeira, or a chart you imported) and every thread in it appears as a swatch, with a search box for a name or number. Click a thread to set the current thread; anything selected changes to it too. While a drawing tool is on (line, satin, fill, shapes, freehand), the thread is for the next shapes you draw: the shape you just finished keeps its thread, so you can pick a thread, draw, pick another and draw again. To recolor the shape you just drew, press **Esc** (it stays selected) and click the thread. The chart you pick here is the one **Choose Thread from Chart** opens with. The panel also lists the design's threads in sewing order underneath; drag the bar above that list up or down to give more room to the list or to the library, and double-click the bar to let the list fit its threads again.

**The design's palette.** Each design keeps a short row of threads, saved with it, in a strip under the canvas. A new design starts with the eight basic colors. Clicking a thread anywhere (the library, the chart dialog or the palette itself) adds it to the palette if it isn't there yet. **+** adds the current thread, **−** takes it out, and **Remove unused** clears every thread no object sews in; a thread objects still sew in stays (hover over it to see how many objects use it). The button beside the chart menu in the Threads panel, or **View › Palette Under Canvas**, docks the palette at the top of the Threads panel instead, and back.

**Real threads (⌥T).** **Choose Thread from Chart** picks threads by brand and color number:
- **Current thread and selection:** the closest matches are listed first, or search by name or number.
- **Every thread in the design:** previews each thread beside its closest chart thread before **Match All** changes them. A muted color may match a gray if the chart has nothing closer.
- Built-in charts, in two sections of the chart menu:
  - **Machine palettes:** Brother, Janome and Husqvarna Viking. Their numbers are each machine's own color numbers, which may differ from the number on the spool.
  - **Thread brands**, with real spool numbers: Brother Embroidery and Country, Madeira Polyneon and Rayon, Isacord, Robison-Anton Polyester and Rayon, Sulky Polyester and Rayon, Floriani, Gunold, Marathon Polyester and Rayon, Mettler Poly Sheen, Hemingworth, Fil-Tec Glide, Simthread (and its 63 Brother colors), Janome, DMC and Coats Alcazar, from Ink/Stitch. Their colors are screen approximations of the real spools.
- **Import Chart…** adds any other GIMP palette (`.gpl`) file, such as Ink/Stitch's other brand charts (github.com/inkstitch/inkstitch, `palettes` folder). Imported charts get their own section, and one with a built-in chart's name replaces it.
- A chart thread's brand and number appear in the Threads panel, on the worksheet, in the thread list and in PES files.

**Fabric type** (Design panel): **Woven**, **Knit**, **Towel / fleece**, **Denim / canvas** or **Felt / patch twill**. It sets starting density, compensation and underlay for new fills and satins, and names the stabilizer to use. If the design already has shapes, you're asked whether to update them. These are rules of thumb; adjust them after a test sew-out.

| Fabric | Main changes | Stabilizer |
| --- | --- | --- |
| Woven | the app's standard settings | tear-away |
| Knit | lighter fills (0.45 mm), more compensation (0.35 mm), more satin underlay* | cut-away |
| Towel / fleece | denser fills (0.35 mm), more satin underlay* | cut-away, plus water-soluble topping |
| Denim / canvas | less compensation (0.15 mm) | tear-away |
| Felt / patch twill | least compensation (0.10 mm), light fill underlay | tear-away, or none |

\* Satins on Auto underlay stay on Auto and get an edge run plus zigzag from 2 mm wide; satins with a chosen underlay get a zigzag.

**Fabric color** (Design panel) only changes how the design looks on screen.

## Hoops

Choose your hoop under **Sewing area** in the Design panel:

| Brand | Hoops |
| --- | --- |
| Brother | 4 × 4, 5 × 7, 6 × 10, 8 × 8, 8 × 12, 9.5 × 14 in |
| Baby Lock | 4 × 4, 5 × 7, 6 × 10, 8 × 8, 7 × 12, 8 × 12, 9.5 × 9.5, 9.5 × 14 in |
| Janome | SQ14, RE20b, SQ20b, SQ23, RE28b, RE36b |
| Elna | SQ14, RE20b, RE20a, SQ20b, RE28b, RE36b |
| Husqvarna Viking / Pfaff | 80 × 80, 100 × 100, 115 × 120, 120 × 120, 150 × 150, 100 × 180, 200 × 200, 150 × 240, 200 × 260, 260 × 260, 200 × 360, 260 × 360, 350 × 360 mm |
| Bernina | Small, Medium, Large Oval, Midi, Mega, Maxi, Jumbo |
| Singer | 100 × 100, 100 × 170, 100 × 180, 130 × 180, 150 × 260, 160 × 260 mm |

Hoops are listed upright; **Turn sideways** swaps width and height. You can also type any size or choose an oval. New designs start in the hoop you picked last. Stitches outside the hoop are refused at export.

**My hoops.** For a hoop that isn't listed (a magnetic hoop, say), add it once in **Settings › New designs › My hoops**: **Add Hoop**, then give it a name, its sewing area's width × height and, if it's round, tick **Oval**. Your hoops appear at the top of every hoop menu, and a design in one shows its name under **Sewing area**. The hoop menu's **Add a Hoop of My Own…** (or **Edit My Hoops…**) opens that page. Deleting a hoop there doesn't change designs already using it.

### Multi-hooping

For a design bigger than your hoop: it's sewn in several hoopings, re-hooping the fabric between them. Tick **Multi-hooping** under **Sewing area** in the Design panel. OpenHoop places enough hoopings to cover the design, overlapping by at least 16 mm, and picks the **Hoopings** tool (**⌥⇧H**, under View).

- **On the canvas** each hooping is a dashed outline in its own color, with its number. Drag one with the Hoopings tool to move it.
- **In Properties** the Hoopings tool lists the hoopings in the order they're sewn, with the stitches and threads each one sews. Click one to fade what the others sew. **Add ← → ↑ ↓** puts a new hooping beside the picked one, **Auto layout** starts over with the fewest hoopings that cover the design, and **Remove** takes out the picked one.
- **What goes where:** each object sews in the first hooping that holds all of its stitches. A letter's parts, a group and a branch always stay together, so a word can cross hoopings but a letter can't. Anything that fits no hooping is outlined in red, and saving waits until you move a hooping, add one, or make the object smaller. When a hooping puts an object on top of one it used to sew under, the list says so.
- **Alignment marks** (on unless you untick them; a box with an X, or a cross): two small marks where a hooping overlaps the one before it. The earlier hooping sews them at its end. The later one starts with the same marks, then stops: after re-hooping, step the machine to the first stitch without sewing and line the needle up over the first mark, sew the marks, and check they landed on the old ones before going on.
- **Save Hoopings for Machine…** (the button at the bottom of the list, or **Export Machine File** while multi-hooping is on) saves one file per hooping, named after the name you type (*Towel – hooping 1 of 3.pes*), and a **hooping sheet** PDF beside them: each hooping's thread steps, with how to hoop for it at the top of its notes. **File › Production Worksheet** shows the same sheet.

Multi-hooped projects are saved as file version 7, which OpenHoop 0.6.8 and earlier can't open.

## Checking and saving for the machine

**Thread View.** Press **T** (or the Thread View button under View) to switch between Thread View and the stitch view. Thread View draws each stitch as its own strand of thread, 0.45 mm wide, dark where it dives into the cloth and bright in the middle. Like real thread under a lamp, stitches shine more when they run across the light (which comes from the top left) and less when they run towards it, so satin columns look rounded and you can see which way a fill runs. You see roughly how the design will sew out; travel moves between pieces and needle points are hidden. The stitch view draws thin lines and shows travel moves dashed, which is handier for checking the sewing path. The app remembers which one you used last.

**Stitch player.** The player sits at the right end of the tool strip, under the caption **Player** (at the bottom of the tool rail when the tools are down the left side). Press **Space** or **⇧R** (or ▶) to watch the design sew, and **Home** (or ⏮) to go back to the start. Its top line names the color (and the object) that sews next. The timeline under the buttons shows the design's thread colors as blocks in sewing order, with scissors above it at each trim, a terracotta mark at each stop, and ticks below it where each object starts; click or drag on it to step through the design. The buttons either side of ▶ jump to the previous or next color (an arrow with a dot) and object (an arrow with a square), and ⏭ to the end; in a narrow window only the color jumps show. From the keyboard, with nothing selected: **←** / **→** step back or on one stitch and **↑** / **↓** ten (hold them down to keep going), **PgUp** / **PgDn** go to the previous or next color, **⇧T** / **⌘T** the previous or next object, **⌥←** / **⌥→** the previous or next trim, and **End** shows the whole design again. These are also in the View menu. **.** (period) shows the needle points. The speed menu (**120 st/s** to start) sets how many stitches it sews per second (12, 120, 500 and 2,000 to choose from; a machine sews about 12), and you can switch while it plays. Change the four speeds in **Settings › Tools & player**. For a one-off speed, choose **Custom Speed…** (1–5,000) in the menu. In the tool rail down the left, the speeds are buttons instead: right-click them for **Custom Speed…**. Each time the app opens, the player starts at the second speed.

### Stop at Jumps

Machines without a thread cutter, such as the Brother SE600, can't cut the thread when the needle moves to the next part: the thread is left lying across the fabric (a jump), to snip by hand afterwards, and on the way it can catch. **Stop at Jumps** (the button beside **In sewing order** in the **Threads** panel) gives each object that ends in a jump **Stop after**, so the machine pauses there as it would for a thread change. Snip the loose thread, keep the same thread on, and press Start to carry on. It works on the selection, or on the whole design with nothing selected. Click it again (it now says **Remove Jump Stops**) to take those stops off; stops you set yourself stay. Each stop counts as a thread step on the machine's screen and worksheet, and machine files hold at most 255. If you told **Set Up Your Machine** that your machine doesn't cut threads, the export check lists any jumps still without a stop.

To see where the machine will stop before you sew, turn on **Pause at trims** (the scissors button beside the stitch player): playing then stops at every trim, stop and thread change, as the machine would. Press Play to carry on.

**Density map.** Turn on **View → Density Map** (or **Density** in the Show list) to color the spots that lay too much thread, in 1 mm squares. They show in both views and update as you edit.
- **Yellow** is heavy: more than about 2 layers of fill (for example, two satins crossing). One layer is an ordinary tatami fill at 0.40 mm.
- **Red** is too dense: more than about 3 layers, or 6 or more needle holes inside a quarter of a millimetre. Expect stiff patches there, broken thread, or holes cut in the fabric.
- The status line gives the total area of each.

**Test swatches.** Not sure which row spacing or compensation suits your fabric? Select one line, fill or satin and choose **Digitize → Make Test Swatches…**.
- Pick the setting to step (row spacing, stitch length, compensation, compensation %, fill angle or underlay spacing; only the ones that change this object's stitches are offered), the value to start at, the step and how many (2–25).
- The preview shows them laid out in your hoop. **Make Swatches** opens them as a new design.
- Each copy is named after its value ("Row spacing 0.35 mm") and they sew in order, top left first, so you can tell them apart on the fabric.
- If they don't fit the hoop, make fewer or shrink the shape first.

**Save your work** as a `.stitchproj` project; that's what you keep editing. Machine files are output only.

**Export:**
- **File → Export Machine File…** (**⌘E** or **⇧E**) saves the stitches for your machine. Pick the format from the **Format** menu at the bottom of the save window: PES 6 (the default, for Brother and Baby Lock), PES 1, PEC, DST, EXP, JEF, VP3 or XXX. OpenHoop remembers the one you used last.
- Every export is read back and checked before saving: needle positions, colors, stops, travel and hoop bounds. If anything changed, nothing is saved.
- **File → Export Thread List…** saves a spreadsheet (CSV) of the thread order, with brands and numbers, for the format you pick. Use it for DST and EXP, which store no colors.

**Production worksheet (⌘P).** A page to keep beside the machine:
- size, stitch count, thread steps, trims, stops, and the sewing time at your machine's speed (set it in the preview)
- the fabric and its stabilizer
- a picture of the design, **actual size** when it fits (a 10 mm bar checks the printer kept 100%), so you can hold it up to the garment
- a table of thread steps with tick boxes, marking each **Then stop**

Print it, or choose **PDF** in the print dialog to save it.

## Importing machine files

**⌥⌘O** imports PES, PEC, DST, EXP, JEF, VP3 or XXX into the open design, at its original size and place. Each thread change becomes a block you can move, turn, mirror, recolor, reorder or combine with new work. These are finished stitches, not editable shapes: you can't edit their points or change their stitch type, and resizing changes their density. Colors the file doesn't store come in as **Unknown thread**; pick the right thread for each block.

**Recognize Objects** turns imported stitches back into shapes, so they resize at the same density and can be edited. Select one or more imported blocks and choose **Digitize › Stitch › Recognize Objects** (or **Turn into: Fills & satins** in the Stitch tab of **Properties**, or right-click them in the sewing order). OpenHoop works out from the stitches which parts are fills (with their outline, holes, row angle, spacing, stitch length and tatami pattern) and which are satin columns (with their spacing; a satin that goes all the way round comes back as a closed ring), and makes them into fills and satin columns of their own. Underlay and travel between parts are left out, since the new objects sew their own; stops stay. Parts that are neither stay as imported stitches, and the status line says how many stitches that is. It's one step: **⌘Z** puts the imported stitches back. Things to check afterwards:
- Picture and Random tatami patterns come back as Smooth (pick the pattern again in Properties). A hand-stitched fill comes back with **Hand stitch** on, at the nearest Strength; its random holes won't be exactly the original's.
- A satin sewn in separate passes may come back as two columns.

## Making it yours

**Keyboard shortcuts.** **⌘,** → **Keyboard Shortcuts**: search for any command and click **Record** to give it a key. Commands can have several shortcuts; clashes are flagged, and you can save named profiles and import or export them.

**Panels** work like Photoshop's:
- Drag a panel's tab onto another panel to join it, to the top or bottom of a group to stack it, onto the canvas to float it, or to the canvas edge to dock it.
- The **Window** menu shows or hides each panel, and saves, recalls and resets layouts.

**Tabs:** designs open as tabs in the window's title bar; **⌘N** or **+** starts a new one. An orange dot marks unsaved changes. **⌘W** or the tab's **×** closes a design (asking to save first); **⌃⇥** and **⌃⇧⇥** (or **⇧⌘]** and **⇧⌘[**) move between tabs. Closing the window closes each design in turn.

**Light or dark:** **Settings → Look → Appearance** keeps OpenHoop light or dark, or **Match Mac** follows the Mac's own setting (the default).

**Around the hoop:** **Settings → Look** sets the color behind the hoop, or follows light and dark mode.

**Grid & snap:** **Settings → Measuring** sets how far apart the grid's lines are (5, 10 or 20 mm, or ¼, ½ or 1 in; half that when zoomed in) and the steps Snap moves points to (0.5, 1 or 2 mm, or 0.025, 0.05 or 0.1 in).

**New designs and objects:** **Settings → New designs** sets what things start with:
- **New designs:** the fabric type, and the hoop: the one you used last, or one you pick there (then choosing another hoop for one design doesn't change it).
- **New objects:** the stitch length of lines and fills, the fill angle, and satin compensation, for shapes you draw. Row spacing, pull compensation and underlay come from the design's fabric type; lettering, monograms and imports keep their own settings.
- **Machine:** how many stitches a minute your machine sews, for the time estimate in the status bar and on worksheets.

**Millimeters or inches:** **Settings → Measuring**, or **View → Use Inches**, switches how sizes and positions are shown and typed: object, design and hoop sizes, positions, start and end points, the rulers, guides, Measure, nudge, lettering and monogram height, and the worksheet. In inches the grid draws a line every ½ in (¼ in zoomed in) and Snap rounds to 0.05 in, unless Grid & snap is set finer or coarser. Stitch settings (stitch length, row spacing, satin and border widths, underlay, compensation) always stay in millimeters, as digitizers usually give them. Designs are saved the same either way, so switching never changes a design.

**Updates:** OpenHoop looks for a new version once a day while it's open, and **OpenHoop → Check for Updates…** looks right away. When there is one, a window shows what's new: **Install Update** downloads it, installs it and reopens OpenHoop, **Remind Me Later** asks again another day, and **Skip This Version** waits for the one after. Only updates signed by OpenHoop's maker are installed. Nothing about you or your designs is sent; it only reads the list of versions on openhoop.app. **Settings → Updates** switches the daily check off, or checks now.

**Toolbar:** secondary-click it to customize.

## Keyboard shortcuts

These are the starting keys; every one can be changed. Tools on a function key also have a letter, since Mac keyboards need **fn** for F1–F12.

| Tools | | Commands | |
| --- | --- | --- | --- |
| Select | O | Undo / Redo | ⌘Z / ⌘Y |
| Edit nodes (Reshape) | H | Cut / Copy / Paste | ⌘X / ⌘C / ⌘V |
| Pan | P | Duplicate | ⌘D |
| Running stitch | ⇧N or F8 | Group / Ungroup | ⌘G / ⌘U |
| Satin column | ⇧A or F4 | Lock | K |
| Satin column from line | ⇧I or F6 | Mirror across / up and down | ⌘1 / ⌥1 |
| Fill | F3 or ⌥F | Select all | ⌘A |
| Convert to fill | ⇧M | New / Open / Save | ⌘N / ⌘O / ⌘S |
| Lettering / edit lettering | A / ⌥L | Import image / SVG / machine file | ⌘I / ⇧⌘I / ⌥⌘O |
| Appliqué | F7 or ⌥Q | Export machine file | ⌘E or ⇧E |
| Outlines & offsets | ⇧⌘O | Production worksheet | ⌘P |
| Underlay on/off / show | U / ⇧U | Fit hoop / zoom in / zoom out | ⌥0 / Z / ⇧Z |
| | | Zoom box / real size / to selected | B / 1 / ⇧0 |
| | | Zoom to design | 0 |
| | | Show stitches / outlines / connectors / hide unselected | S / L / ⇧C / ⇧S |
| | | Measure | M |
| | | Hoopings | ⌥⇧H |
| | | Review sewing order | ⌥⇧R |
| Knife / weld / smooth shapes | ⌥K / ⌥W / ⌥N | Sew earlier / later | ⌘[ / ⌘] |
| Remove overlaps | ⇧⌘E | Rotate left / right 90° | ⌥⌘← / ⌥⌘→ |
| Laydown | ⌥⇧L | Show / hide object | ⇧⌘H |
| Branching | I | Sewing order / Design panel | ⇧L / ⌥P |
| Add / remove stitch angles | ⌃H / ⌃⇧H | Sewing order, Design, Reference image, Threads panels | ⌥⌘1 / ⌥⌘2 / ⌥⌘3 / ⌥⌘4 |
| Edit stitches | E | Clear guides | ⇧⌘X |
| Add monogram / wreath | ⌥⇧M / ⌥⇧W | | |
| Hole in fill | ⌥H | Grid / snap to grid | ⇧G / ⇧⌘G |
| | | Rulers & guides | ⌘R |
| Start & end points | ⌥E | Show needle points | . (period) |
| Move & size artwork | ⌥D | Show / hide reference image | D |
| Auto-digitize | ⌥M | Play / pause stitches (Space finishes the shape while drawing), back to start | Space or ⇧R, Home |
| Choose thread from chart | ⌥T | Settings | ⌘, |
| Insert / delete node | ⌥⇧I / ⌫ or ⇧⌫ | Finish / cancel path | Return or Space / Esc |
| Open / closed shape | ⌥O / ⌥S | Freehand open / closed shape | ⌥⇧O / ⌥⇧S |
| Rectangle / ellipse / basic shapes | ⌥R / ⌥J / ⌥B | Step stitches, with nothing selected: 1 / 10 | ← → / ↑ ↓ |
| | | Previous / next color, object, trim | PgUp / PgDn, ⇧T / ⌘T, ⌥← / ⌥→ |
| | | End of design | End |
| | | Next / previous design tab | ⌃⇥ / ⌃⇧⇥ |

## When something sews wrong

| What you see | What to try |
| --- | --- |
| The machine doesn't list the file, or shows a blank | Check the format against [the table above](#your-first-sew-out). On an older Brother or Baby Lock, export as **PES 1**. Check the machine's manual for where on the USB stick it looks for designs |
| "Too large for the hoop", or the machine refuses the size | The hoop under **Sewing area** must match the hoop on the machine. A design bigger than your hoop can be sewn in parts: [Multi-hooping](#multi-hooping) |
| Loose threads across the fabric between parts | Your machine doesn't cut them: use [Stop at Jumps](#stop-at-jumps), or snip them after. **Review Sewing Order** (**⌥⇧R**) shows every move and warns about long ones |
| The fabric puckers or ripples around a fill | Use the stabilizer **Fabric type** suggests, hooped drum-tight. Set the right **Fabric type** for the design. For big fills, a tatami **Underlay 2** (crossed tatami) holds the fabric better |
| A gap between a fill and its outline, or satins come out narrower than drawn | Thread pulls the fabric in. Raise the satin's **Compensation** or **% of width**, or the fill's **Expansion**. [Test swatches](#checking-and-saving-for-the-machine) sew several values side by side so you can pick |
| Thread breaks, or stiff, bulletproof patches | Too many stitches in one place. Turn on **View → Density Map**, and open up the red areas (wider row spacing, or **Remove Overlaps** so a fill isn't sewn under a shape on top) |
| Satin columns look thin or show fabric | Make **Row spacing** smaller (denser), or check that underlay is on |
| Small lettering is unreadable | Use an embroidery font at a size it was made for, not a Mac font under 10 mm |
| Something else | **Help › Report a Problem…** opens a form on GitHub. A photo of the sew-out and the design file help a lot |

## Known limits

**Machine testing.** Designs have been sewn on a Brother SE600 (100 × 100 mm hoop). Export checks read each file back with the same library that wrote it; they don't prove a machine will accept it or that the stitches look right. Trim and color behavior varies between machines. Confirm your machine model before the first sew-out. Brother files larger than 100 × 100 mm haven't been sewn yet; JEF can only describe Janome hoops up to 200 × 200 mm (use DST for larger ones).

**Stitches:**
- A satin pair clicked right-then-left would twist the column, so OpenHoop swaps it back when you finish drawing (or continuing) the column; a column twisted later by editing shows **Untangle** in Properties. Columns whose stitches still cross are refused; split sharp bends into separate columns. Each satin is limited to 5,000 edge pairs.
- Parts of a shape are joined by short travel runs sewn inside it where possible (up to 150 mm while they'll be covered, 40 mm after); longer gaps use trims. Where a tatami, wave or gradient fill's rows split at a notch or hole, the side branch is sewn there and back (the needle travels out through it while it's bare, then sews it back over that run), so the fill sews in one sweep with its travel covered. Other fills can still run travel over sewn fill near edges, so check it at the sew-out.
- Stitches shorter than 0.3 mm are merged into the next stitch, as most digitizing software does, so a very small corner can be rounded off slightly. Imported machine files keep every stitch.
- Contour fills spiral smoothly on round shapes and on shapes whose corners are no sharper than about 60° (squares, triangles, most letters). Shapes with sharper points (stars) show a short step line from ring to ring; it runs from the Start point toward the middle, so put the start where it shows least. Radial fills crowd a little where the edge comes close to the center.
- Underlay that won't fit at the chosen inset is left out, with a warning.

**Lettering:** Updating lettering rebuilds every letter. Stitch settings changed in Properties are kept: a change made to every part of one stitch kind (say, all the satins) goes on the new letters too, and a change to single letters stays on them as long as their line's text is the same (a new font, size or shape keeps it). Stitch angle lines and other hand edits to a letter's shape or stitches are lost; Undo brings them back. Letters moved with Edit Nodes are kept. The embroidery fonts were tuned for Ink/Stitch, whose underlay and compensation differ a little, so test-sew small text.

**Auto-digitize** traces touching colors separately; fills reach under the parts sewn over them, but check where colors meet at the sew-out. Photos and gradients reduce to flat color patches.

**Not yet available:** nested groups.

### SVG support

- **Supported:** paths (all commands), rectangles, circles, ellipses, lines, polylines and polygons; group transforms; `viewBox`; px, mm, cm, in, pt and pc units; solid fill and stroke colors (hex, `rgb()` and all 148 CSS color names); even-odd and nonzero fills with holes; `<style>` blocks whose rules pick shapes by tag, `.class` or `#id` (as design apps write them); `<use>` copies and symbols.
- **Gradients:** a straight (linear) gradient comes in as two outlines on top of each other, one per end color. Select both (drag a box around them) and choose **Fill**: each becomes a gradient fill, the first color solid where the artwork's gradient starts and the second solid where it ends, so they blend across the shape. Gradients with more than two colors blend their end colors only; radial (circular) gradients come in as one flat color, their middle one.
- **Not supported** (reported or refused): style rules with other selectors (such as `g > path` or `:hover`, skipped with a note), linked stylesheets, text, nested viewports, masks, clipping, filters, markers, patterns and external files. Export such files with inline styles and outlined text.
- **Limits:** UTF-8, 5 MB, and 2,000 points per shape. Overlapping shapes are merged as points (the report says so). Strokes become center lines; their width isn't digitized.

### Machine-file import details

- Stitches come in exactly as stored, without added ties or resampling. Stitches over 10 mm are reported.
- PES/PEC repeated colors stay as thread changes (they may be stops). DST and JEF have no trim command of their own, so three or more jumps in a row after sewing come in as a trim (the jumps stay too), as most machines read them. JEF color zero is read as a stop.
- Header settings, separate color files, thumbnails and original digitizing objects aren't kept.
- Limits: 5 MB, 100,000 commands and 1,000 thread blocks.

### Export formats

| Format | Colors | Notes |
| --- | --- | --- |
| PES 6 / 1 | PES 6 stores exact colors; PES 1 uses Brother's palette | Must fit the chosen hoop; travel can become a trim. Brother machines place the design in the middle of the hoop (move it on the machine's screen) |
| PEC | Brother palette | Hoop is checked |
| DST | none stored (use the thread list) | Trims depend on machine setup |
| EXP | none stored (use the thread list) | Trim behavior varies by machine |
| JEF | Janome palette | Picks a standard hoop from the design's size |
| VP3 | exact colors | Travel is trimmed; check the first move at the sew-out |
| XXX | exact colors | At most 21 thread blocks |

Machine files don't keep the design's place in the hoop. PES and PEC files start at the design's top-left corner and the other formats at its center, as other embroidery software writes them, so place the design on the machine. Stops are saved as a repeated color, with a reminder to keep the same thread. Except XXX, files hold at most 255 thread blocks including stops. Leave a little room at the hoop's edges: trim moves outside the hoop are refused.
