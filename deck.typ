// No Western Blot, original design. Card text comes from cards.csv; this file only sets the design.
// deck_blot.typ reuses the card list, the card back and the rules page from here.
#set document(title: "No Western Blot")
#set text(font: ("Inter", "DejaVu Sans"), fill: rgb("#1b1f26"), hyphenate: false)
#let display = ("Inter Display", "DejaVu Sans")

#let W = 2.5in
#let H = 3.5in
#let bleed = 0.12in
#let pad = 11pt
#let target-size = 24pt        // the same on every card
#let panel-top = 97pt
#let panel-r = 9pt
#let label = sys.inputs.at("label", default: "")   // optional line at the foot of every card

// Header colour for each category. A category not listed here takes the next spare colour.
#let named-colours = (
  "DNA & RNA": rgb("#1f5fbf"), "Cloning": rgb("#b3401f"), "Protein": rgb("#7a3a9c"),
  "Cells & Imaging": rgb("#17794a"), "Bench Gear": rgb("#4a4f57"), "Mix & Measure": rgb("#a3176a"),
)
#let spare-colours = (rgb("#0f6f7c"), rgb("#8a5a00"), rgb("#4b45b0"), rgb("#9c2f3f"), rgb("#3f6b1f"), rgb("#5c4633"))

#let own-colour = rgb("#8a5a00")   // the blank sheet for a category of your own

// cards.csv columns: category, difficulty (1 to 3), word, five forbidden words, line_break.
// line_break is optional: the word with | where a long word should wrap.
#let cards = csv(bytes(read("cards.csv").replace("\u{feff}", "")), row-type: dictionary).map(r => {
  assert(r.difficulty in ("1", "2", "3"), message: "difficulty must be 1, 2 or 3: " + r.word)
  (cat: r.category, diff: int(r.difficulty), word: r.word,
   show-as: if r.line_break == "" { r.word } else { r.line_break.replace("|", "\n") },
   no: range(1, 6).map(i => r.at("forbidden_" + str(i))))
})
#let categories = cards.map(c => c.cat).dedup()
#let colours = {
  let out = (:)
  let spare = 0
  for c in categories {
    if c in named-colours { out.insert(c, named-colours.at(c)) } else {
      out.insert(c, spare-colours.at(calc.rem(spare, spare-colours.len())))
      spare += 1
    }
  }
  out.insert("", own-colour)
  out
}
// Blank cards to write on: 9 for each category, then 9 with the category left open.
#let blank = sys.inputs.at("blank", default: "no") == "yes"
#let blank-card(k) = (cat: k, diff: 0, word: "", show-as: "", no: ("",) * 5)
// Sheets of up to 9 cards, one category per sheet, numbered in the order they print.
#let sheets = if blank { (..categories, "").map(k => (blank-card(k),) * 9) } else {
  categories.map(k => cards.filter(c => c.cat == k).chunks(9)).join()
}
#let write-box(w, h, r: 5pt) = rect(width: w, height: h, radius: r, fill: white)

#let dots(n, c, size: 5.2pt, gap: 2.6pt, w: 0.9pt) = box(stack(dir: ltr, spacing: gap,
  ..range(3).map(i => circle(radius: size / 2, stroke: w + c, fill: if i < n { c } else { none }))))

// ---- Tone-on-tone motif for each category, drawn in a 180 x 97 pt header ----
#let ghost = white.transparentize(90%)
#let ln(w) = stroke(paint: ghost, thickness: w, cap: "round")
#let motif(cat) = {
  if cat == "DNA & RNA" {           // double helix
    let y0 = 48pt
    let a = 25pt
    let pt(x, s) = (x * 1pt, y0 + s * a * calc.sin((x - 60) / 42 * calc.pi))
    let strand(s) = {
      let xs = range(60, 190, step: 2)
      curve(stroke: ln(6pt), curve.move(pt(xs.at(0), s)), ..xs.slice(1).map(x => curve.line(pt(x, s))))
    }
    place(strand(1)); place(strand(-1))
    for x in range(67, 190, step: 7) {
      let d = calc.abs(calc.sin((x - 60) / 42 * calc.pi))
      if d > 0.45 { place(line(start: pt(x, 1), end: pt(x, -1), stroke: ln(2pt))) }
    }
  } else if cat == "Cloning" {      // plasmid ring with an insert
    place(dx: 106pt, dy: 23pt, circle(radius: 33pt, stroke: ln(7pt)))
    let arc(a, b, r) = {
      let p(t) = (139pt + r * calc.cos(t * 1deg), 56pt + r * calc.sin(t * 1deg))
      curve(stroke: ln(9pt), curve.move(p(a)), ..range(a + 4, b + 1, step: 4).map(t => curve.line(p(t))))
    }
    place(arc(-60, 28, 19pt)); place(arc(120, 200, 19pt))
  } else if cat == "Protein" {      // gel lanes
    for (i, ys) in ((22, 44, 70), (30, 58), (22, 36, 62, 80), (50, 74)).enumerate() {
      for y in ys { place(dx: 84pt + i * 24pt, dy: y * 1pt, rect(width: 18pt, height: 6pt, radius: 3pt, fill: ghost)) }
    }
  } else if cat == "Cells & Imaging" {  // neighbouring cells with nuclei
    for (x, y, r, n) in ((134, 44, 30, 11), (176, 78, 24, 9), (92, 84, 20, 7), (182, 16, 18, 7)) {
      place(dx: (x - r) * 1pt, dy: (y - r) * 1pt, circle(radius: r * 1pt, stroke: ln(4pt)))
      place(dx: (x - n + 3) * 1pt, dy: (y - n - 2) * 1pt, circle(radius: n * 1pt, fill: ghost))
    }
  } else if cat == "Bench Gear" {   // rack of tubes
    for i in range(4) {
      let x = 86pt + i * 25pt
      place(dx: x - 2pt, dy: 24pt, rect(width: 20pt, height: 6pt, radius: 2pt, fill: ghost))
      place(dx: x, dy: 32pt, curve(fill: ghost,
        curve.move((0pt, 0pt)), curve.line((16pt, 0pt)), curve.line((16pt, 30pt)),
        curve.line((10pt, 52pt)), curve.quad((8pt, 55pt), (6pt, 52pt)), curve.line((0pt, 30pt)), curve.close()))
    }
  } else {                          // graduated scale (also used for any new category)
    for i in range(13) {
      let long = calc.rem(i, 4) == 0
      place(line(start: (180pt - if long { 62pt } else { 36pt }, 25pt + i * 5.6pt), end: (172pt, 25pt + i * 5.6pt), stroke: ln(3pt)))
    }
  }
}

#let card(c, n) = {
  let col = colours.at(c.cat)
  let num = if n < 10 { "0" + str(n) } else { str(n) }
  box(width: W, height: H, clip: true, {
    if not blank { place(motif(c.cat)) }
    // top row: number, category, difficulty
    let top-line = text(size: 7.5pt, weight: "semibold", fill: white, tracking: 0.5pt, if blank { upper(c.cat) } else { num + h(5pt) + upper(c.cat) })
    context assert(measure(top-line).width <= W - 2 * pad - 26pt, message: "too wide: category " + c.cat)
    place(dx: pad, dy: 12pt, top-line)
    if blank {     // white dots, category strip and word box that take a pen
      place(top + right, dx: -pad, dy: 10.5pt, dots(3, white, size: 8.5pt, gap: 3pt, w: 0pt))
      if c.cat == "" { place(dx: pad, dy: 7pt, write-box(108pt, 16pt, r: 3pt)) }
      place(dx: pad, dy: 30pt, write-box(W - 2 * pad, panel-top - 38pt, r: panel-r))
    } else { place(top + right, dx: -pad, dy: 12.2pt, dots(c.diff, white)) }
    // target word, one size on all cards, centred between the top row and the panel
    let w = c.show-as
    let body = {
      set text(font: display, size: target-size, weight: "bold", fill: white, tracking: -0.2pt, top-edge: "cap-height", bottom-edge: "baseline")
      set par(leading: 9pt)
      w.split("\n").join(linebreak())
    }
    context {
      let m = measure(body)
      assert(m.width <= W - 2 * pad, message: "too wide: word " + c.word)
    }
    place(dx: pad - 0.5pt, dy: 24pt, box(height: panel-top - 24pt, width: W - 2 * pad + 1pt, align(left + horizon, body)))
    // forbidden words
    let ph = H - panel-top - pad - if label == "" { 0pt } else { 9pt }
    if label != "" { place(bottom + center, dy: -8.5pt, text(size: 5.6pt, weight: "semibold", fill: white, tracking: 0.7pt, label)) }
    place(dx: pad, dy: panel-top, box(width: W - 2 * pad, height: ph, radius: panel-r, fill: white, inset: (x: 11pt, y: 5pt), {
      let row = (ph - 10pt) / 5
      for (i, f) in c.no.enumerate() {
        let t = text(size: 13.5pt, weight: "medium", f)
        context assert(measure(t).width <= W - 2 * pad - 22pt, message: "too wide: forbidden word " + f + " on card " + c.word)
        place(dy: i * row, box(height: row, align(horizon, t)))
        if i > 0 { place(dy: i * row, line(length: 100%, stroke: 0.5pt + col.lighten(if blank { 45% } else { 65% }))) }
      }
    }))
  })
}

// ---- Card back: a 96-well plate whose filled wells draw a double helix ----
// Looks the same upside down, and carries no category, so a face-down card gives nothing away.
#let back-ground = rgb("#1c2233")
#let card-back(palette) = box(width: W, height: H, clip: true, {
  let pitch = 17.4pt
  let r = 6.1pt
  let cols = palette.map(c => c.lighten(28%))
  for row in range(12) {
    let c = cols.at(calc.min(row, 11 - row))
    let s = 3.5 * calc.sin((row - 5.5) / 5.5 * calc.pi)
    let (a, b) = (calc.round(3.5 + s), calc.round(3.5 - s))
    if row >= 6 { a = 7 - calc.round(3.5 + 3.5 * calc.sin((5.5 - row) / 5.5 * calc.pi)); b = 7 - calc.round(3.5 - 3.5 * calc.sin((5.5 - row) / 5.5 * calc.pi)) }
    for col in range(8) {
      let on = col == a or col == b
      let rung = col > calc.min(a, b) and col < calc.max(a, b)
      place(dx: W / 2 + (col - 3.5) * pitch - r, dy: H / 2 + (row - 5.5) * pitch - r,
        circle(radius: r, stroke: if on { none } else { 0.9pt + white.transparentize(70%) },
          fill: if on { c } else if rung { c.transparentize(62%) } else { none }))
    }
  }
})
#let backs = sys.inputs.at("backs", default: "no") == "yes"

// ---- Sheets: 9 cards of one colour, so the colour runs through every cut ----
#set page(paper: "us-letter", margin: 0pt)
#let ox = 0.5in
#let oy = 0.25in
#for (s, sheet) in sheets.enumerate() {
  let col = colours.at(sheet.first().cat)
  let first = sheets.slice(0, s).map(x => x.len()).sum(default: 0) + 1
  page({
    place(dx: ox - bleed, dy: oy - bleed, rect(width: 3 * W + 2 * bleed, height: 3 * H + 2 * bleed, fill: col))
    for (i, c) in sheet.enumerate() {
      place(dx: ox + calc.rem(i, 3) * W, dy: oy + calc.quo(i, 3) * H, card(c, first + i))
    }
    let hair = 0.35pt + col.lighten(45%)
    for k in range(4) {
      let x = ox + k * W
      let y = oy + k * H
      place(line(start: (x, oy - bleed), end: (x, oy + 3 * H + bleed), stroke: hair))
      place(line(start: (ox - bleed, y), end: (ox + 3 * W + bleed, y), stroke: hair))
      for (a, b) in ((0.14in, 0.34in), (8.16in, 8.36in)) {
        place(line(start: (a, y), end: (b, y), stroke: 0.5pt + black))
      }
    }
  })
  if backs {
    page({
      place(dx: ox - bleed, dy: oy - bleed, rect(width: 3 * W + 2 * bleed, height: 3 * H + 2 * bleed, fill: back-ground))
      for i in range(9) { place(dx: ox + calc.rem(i, 3) * W, dy: oy + calc.quo(i, 3) * H, card-back(named-colours.values())) }
    })
  }
}

// ---- Rules page (not in the blank sheets) ----
#let ink = rgb("#1b1f26")
#let level-dots(n) = box(baseline: 0.5pt, dots(n, ink, size: 7pt, gap: 2.4pt, w: 1pt))
#let rules(palette, d: level-dots, word-place: "in the coloured band", list-place: "listed below it") = page(margin: (x: 1in, top: 0.75in, bottom: 0.6in), {
  set text(size: 11.5pt)
  set par(leading: 0.72em, spacing: 1.1em)
  grid(columns: (1fr,) * palette.len(), column-gutter: 5pt, ..palette.map(c => rect(width: 100%, height: 9pt, radius: 4.5pt, fill: c)))
  v(6pt)
  text(font: display, size: 34pt, weight: "bold", tracking: -0.4pt)[How to play]
  if label != "" { v(-6pt); text(size: 10.5pt, weight: "semibold", label) }
  v(4pt)
  [4 or more players, two teams. You need these #cards.len() cards and a phone timer.]
  v(4pt)
  let steps = (
    [Cut out the cards, shuffle, and place them face down.],
    [One player gives clues to their own team for *60 seconds*. The aim is to get the team to say the word #word-place.],
    [The clue-giver may not say any of the five words #list-place, any part of the target word, or its abbreviation or full name. Other forms of a listed word (cut, cutting) count too. No gestures, no spelling, no translating.],
    [One player from the other team watches the card and calls out slips.],
    [Each correct guess scores *1 point*. Each slip gives *1 point to the other team*, and that card is out. Passing is free, but only *twice* per turn.],
    [Teams alternate. After everyone has given clues once, the higher score wins.],
  )
  for (i, s) in steps.enumerate() {
    let c = palette.at(i)
    grid(columns: (24pt, 1fr), column-gutter: 12pt,
      circle(radius: 12pt, fill: c, align(center + horizon, text(fill: white, weight: "bold", size: 12pt, str(i + 1)))),
      std.pad(top: 5.5pt, s))
    v(0pt)
  }
  v(4pt)
  let block-title(t) = text(font: display, size: 16pt, weight: "bold", t)
  let tint = rgb("#f1f2f5")
  block(width: 100%, fill: tint, radius: 9pt, inset: 16pt, {
    block-title[Difficulty]
    v(2pt)
    grid(columns: (40pt, 1fr), row-gutter: 9pt,
      d(1), [anyone who has worked in a wet lab.],
      d(2), [common in molecular and cell biology.],
      d(3), [more specialised, or hard to clue.])
    v(1pt)
    [For a mixed group, start with #d(1) only.]
  })
  block(width: 100%, fill: tint, radius: 9pt, inset: 16pt, {
    block-title[While you test, mark the cards]
    v(2pt)
    grid(columns: (40pt, 1fr), row-gutter: 9pt,
      text(font: "DejaVu Sans", weight: "bold")[✓], [fun as it is],
      [*E*], [guessed in under 5 seconds],
      [*H*], [nobody could clue it],
      [*+*], [write the word everyone used that should be forbidden])
  })
})
#if not blank { rules(named-colours.values()) }
